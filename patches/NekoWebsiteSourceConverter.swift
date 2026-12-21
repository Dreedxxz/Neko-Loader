//
//  NekoWebsiteSourceConverter.swift  (DRAFT — not yet added to the clone)
//
//  Neko Loader: in-app website -> source converter, v1.
//
//  Purpose
//  -------
//  The user pastes ONE URL (an AltStore/SideStore source JSON, a direct .ipa
//  link, an itms-services manifest link, a GitHub repo, an RSS/API/sitemap
//  URL, or a plain public IPA catalog website). This converter detects what
//  it is and returns either:
//    * the original AltStore/SideStore JSON, byte-for-byte (passthrough), or
//    * a locally generated source JSON that the EXISTING decoder in
//      LCAltStoreSourcesView.swift (AltStoreSourceLoader.decode) can read
//      unchanged, so the existing catalog UI, cache, search and Install path
//      (latestVersion.downloadURL -> InstallAppNotification) work as-is.
//
//  Hard rules baked in
//  -------------------
//  * Public pages only. No login, captcha, Cloudflare, paywall or ad-gate
//    bypass. An ephemeral URLSession is used, so no cookies/credentials from
//    the built-in browser (or anywhere) are ever sent by the converter.
//  * If a site needs a human (login/captcha/403), the converter throws
//    `.needsBrowser` with an honest reason; the UI then offers the existing
//    built-in browser (LCWebView) where download detection can still catch
//    a tapped .ipa link. See NekoBrowserDownloadDetector at the bottom.
//  * Bounded work: page/byte/app caps, one overall deadline, same-host
//    crawling only, simple robots.txt Disallow respect, no crawling into
//    private/LAN hosts discovered from a public page.
//  * No external dependencies. Foundation + CryptoKit-free (FNV hash below).
//    iOS 17+ (async/await, URLSession.bytes). SwiftUI is NOT imported: this
//    file is pure model/network code and can live in any target.
//
//  Integration (summary — full notes in the companion .md)
//  -------------------------------------------------------
//  1. Add this file to the LiveContainerSwiftUI target as
//     NekoWebsiteSourceConverter.swift (drop the .draft suffix).
//  2. In AltStoreSourcesViewModel, tag each SourceItem with a kind
//     (.remoteJSON vs .website). On add: run the converter once; store the
//     ORIGINAL pasted URL + kind; cache the returned JSON data with the
//     existing storeCache(_:for:) and decode it with the existing
//     AltStoreSourceLoader.decode(from:baseURL:).
//  3. On refresh of a .website item: re-run the converter on the original
//     URL and replace the cached generated JSON. On failure keep showing
//     the stale catalog plus the error (do not blank the section).
//  4. One instance per conversion; instances are not thread-safe by design
//     (mutable crawl state), which keeps the code simple and race-free.
//

import Foundation

// MARK: - Public API

/// What the pasted URL turned out to be.
enum NekoDetectedSourceKind: String, Codable {
    case altStoreJSON      // Real AltStore/SideStore source; data passed through untouched.
    case directIPA         // The URL itself is one .ipa (or an itms-services manifest).
    case gitHubReleases    // github.com/<owner>/<repo> -> public Releases API assets.
    case apiJSON           // Generic JSON API/feed containing .ipa download fields.
    case rssFeed           // RSS/Atom with .ipa enclosures or item detail pages.
    case sitemap           // sitemap.xml / sitemap index -> detail pages.
    case websiteCatalog    // Public HTML catalog/detail pages parsed into a catalog.
}

struct NekoConversionResult {
    /// JSON data decodable by the existing AltStoreSourceLoader.decode.
    let sourceJSONData: Data
    let kind: NekoDetectedSourceKind
    /// Final URL after redirects (use as baseURL when decoding).
    let finalURL: URL
    let sourceName: String
    let appCount: Int
    /// Non-fatal notes worth surfacing in UI/logs (e.g. "12 pages scanned",
    /// "bundle IDs were synthesized; update matching may be approximate").
    let warnings: [String]
    let convertedAt: Date
}

enum NekoConverterError: LocalizedError {
    case invalidURL(String)
    case unsupportedScheme(String)
    case httpStatus(Int, URL)
    /// Site requires a human: login wall, captcha/Cloudflare check, paywall,
    /// or it blocks automated fetching. UI should offer the built-in browser.
    case needsBrowser(URL, reason: String)
    case noAppsFound(URL, detail: String)
    case malformedSource(URL, detail: String)
    case responseTooLarge(URL)
    case timedOut
    case network(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL(let raw):
            return "That does not look like a valid URL: \(raw)"
        case .unsupportedScheme(let scheme):
            return "Only http, https and itms-services links can be added as sources (got \(scheme))."
        case .httpStatus(let code, let url):
            return "The server answered HTTP \(code) for \(url.host ?? url.absoluteString)."
        case .needsBrowser(_, let reason):
            return reason
        case .noAppsFound(_, let detail):
            return detail
        case .malformedSource(_, let detail):
            return detail
        case .responseTooLarge(let url):
            return "The response from \(url.host ?? "the server") was too large to scan safely."
        case .timedOut:
            return "Scanning the website took too long and was stopped. Try again, or open it in the browser."
        case .network(let message):
            return message
        }
    }

    /// Non-nil when the UI should offer "Open in Browser" as the fallback.
    var browserFallbackURL: URL? {
        switch self {
        case .needsBrowser(let url, _), .noAppsFound(let url, _):
            return url
        case .httpStatus(let code, let url) where code == 401 || code == 403 || code == 429:
            return url
        default:
            return nil
        }
    }
}

struct NekoConverterConfig {
    var maxPagesToScan = 16            // landing page + detail/pagination/feed pages
    var maxBytesPerPage = 2_500_000    // HTML/JSON/XML cap; .ipa bodies are never downloaded
    var maxApps = 200                  // existing UI renders first 50 per source; see notes
    var maxAnchorsPerPage = 600
    var maxDownloadVerifications = 12  // HEAD checks for non-.ipa "download" endpoints
    var requestTimeout: TimeInterval = 12
    var overallDeadline: TimeInterval = 60
    var userAgent = "NekoLoader/1.0 (website source converter; public pages only)"
}

// MARK: - Generated source model (mirrors the existing decoder exactly)
//
// Existing decoder contract (LCAltStoreSourcesView.swift):
//   Source: name (REQUIRED, else whole source rejected), identifier, subtitle,
//           description, iconURL, headerURL, tintColor (hex), website, apps[]
//   App:    name + bundleIdentifier (BOTH required, else app is silently
//           dropped), developerName, subtitle, localizedDescription,
//           iconURL, tintColor, screenshotURLs[], beta, versions[],
//           or legacy version + downloadURL + versionDate + versionDescription
//   Version: version + downloadURL (both required), buildNumber (note: the
//           decoder maps buildVersion <- "buildNumber"), date (ISO-8601 or
//           yyyy-MM-dd), localizedDescription, size (bytes, Int64)
// Relative icon/download URLs are resolved against baseURL by the decoder,
// but we always emit absolute URLs so cached JSON stays valid on its own.

private struct NekoGeneratedSource: Encodable {
    var name: String
    var identifier: String
    var subtitle: String?
    var description: String?
    var iconURL: String?
    var headerURL: String?
    var tintColor: String?
    var website: String?
    var apps: [NekoGeneratedApp]
}

private struct NekoGeneratedApp: Encodable {
    var name: String
    var bundleIdentifier: String
    var developerName: String?
    var subtitle: String?
    var localizedDescription: String?
    var iconURL: String?
    var tintColor: String?
    var screenshotURLs: [String]?
    var beta: Bool?
    var versions: [NekoGeneratedVersion]
}

private struct NekoGeneratedVersion: Encodable {
    var version: String
    var buildNumber: String?
    var date: String?
    var localizedDescription: String?
    var downloadURL: String
    var size: Int64?
}

/// One app candidate collected from any detector, before merging/encoding.
private struct NekoCandidateApp {
    var name: String?
    var bundleIdentifier: String?
    var developerName: String?
    var subtitle: String?
    var description: String?
    var iconURL: URL?
    var screenshots: [URL] = []
    var version: String?
    var buildNumber: String?
    var releaseDate: Date?
    var sizeBytes: Int64?
    var downloadURL: URL
    var isBeta = false
    /// Higher wins when two candidates describe the same download URL.
    var confidence = 0
}

private struct NekoSourceMeta {
    var name: String?
    var subtitle: String?
    var description: String?
    var iconURL: URL?
    var headerURL: URL?
    var website: URL?
}

// MARK: - Converter

final class NekoWebsiteSourceConverter {
    private let config: NekoConverterConfig
    private let session: URLSession

    // Per-conversion crawl state (one instance == one conversion).
    private var deadline = Date.distantFuture
    private var pagesScanned = 0
    private var visited = Set<String>()
    private var warnings: [String] = []
    private var robotsDisallows: [String] = []
    private var robotsLoadedForHost: String?

    init(config: NekoConverterConfig = NekoConverterConfig()) {
        self.config = config
        let sessionConfig = URLSessionConfiguration.ephemeral // no cookies, no credential reuse
        sessionConfig.timeoutIntervalForRequest = config.requestTimeout
        sessionConfig.timeoutIntervalForResource = config.requestTimeout * 2
        sessionConfig.httpAdditionalHeaders = [
            "User-Agent": config.userAgent,
            "Accept": "text/html,application/xhtml+xml,application/json,application/rss+xml,application/atom+xml,application/xml;q=0.9,*/*;q=0.5",
        ]
        self.session = URLSession(configuration: sessionConfig)
    }

    // MARK: Entry points

    /// Accepts raw user input ("example.com/apps", full URL, itms-services…).
    func convert(rawValue: String) async throws -> NekoConversionResult {
        let url = try Self.normalizeInput(rawValue)
        return try await convert(url: url)
    }

    func convert(url inputURL: URL) async throws -> NekoConversionResult {
        deadline = Date().addingTimeInterval(config.overallDeadline)
        pagesScanned = 0
        visited = []
        warnings = []
        robotsDisallows = []
        robotsLoadedForHost = nil

        let scheme = (inputURL.scheme ?? "").lowercased()
        if scheme == "itms-services" {
            return try await convertManifestLink(inputURL)
        }
        guard scheme == "http" || scheme == "https" else {
            throw NekoConverterError.unsupportedScheme(scheme.isEmpty ? "(none)" : scheme)
        }
        if scheme == "http" {
            warnings.append("This site uses plain http; iOS may block downloads from it. https is preferred.")
        }

        // Direct .ipa link: never download the body just to confirm.
        if Self.isIPADownloadURL(inputURL) {
            return try await convertDirectIPA(inputURL, pageMeta: nil)
        }

        // github.com/<owner>/<repo> -> public Releases API (no auth, honest
        // about rate limits). Falls through to HTML if it yields nothing.
        if let repo = Self.gitHubRepo(from: inputURL) {
            if let result = try await convertGitHubReleases(owner: repo.owner, repo: repo.repo, pageURL: inputURL) {
                return result
            }
            warnings.append("No .ipa assets found in GitHub releases; scanned the web page instead.")
        }

        let fetched = try await fetchCapped(inputURL)
        return try await convertFetched(fetched, originalURL: inputURL, allowCrawl: true)
    }

    static func normalizeInput(_ rawValue: String) throws -> URL {
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw NekoConverterError.invalidURL(rawValue) }
        if let url = URL(string: trimmed), let scheme = url.scheme, !scheme.isEmpty {
            let lower = scheme.lowercased()
            guard ["http", "https", "itms-services"].contains(lower) else {
                throw NekoConverterError.unsupportedScheme(lower)
            }
            guard lower == "itms-services" || url.host != nil else {
                throw NekoConverterError.invalidURL(rawValue)
            }
            return url
        }
        // Bare host/path like "example.com/apps" -> assume https.
        guard let url = URL(string: "https://\(trimmed)"), url.host != nil else {
            throw NekoConverterError.invalidURL(rawValue)
        }
        return url
    }

    // MARK: Top-level dispatch on a fetched response

    private struct Fetched {
        var data: Data
        var finalURL: URL
        var statusCode: Int
        var mimeType: String?
        var contentDisposition: String?
        var truncated: Bool
    }

    private func convertFetched(_ fetched: Fetched, originalURL: URL, allowCrawl: Bool) async throws -> NekoConversionResult {
        let url = fetched.finalURL

        // Server handed us a file instead of a page.
        if Self.isIPADownloadURL(url)
            || Self.dispositionFilename(fetched.contentDisposition)?.lowercased().hasSuffix(".ipa") == true
            || fetched.data.starts(with: [0x50, 0x4B, 0x03, 0x04]) { // "PK\x03\x04" zip magic
            return try await convertDirectIPA(url, pageMeta: nil)
        }

        if !(200...299).contains(fetched.statusCode) {
            let bodyText = String(decoding: fetched.data.prefix(200_000), as: UTF8.self)
            if Self.looksLikeCaptchaOrChallenge(bodyText) || fetched.statusCode == 401 || fetched.statusCode == 403 {
                throw NekoConverterError.needsBrowser(url, reason:
                    "This site blocked automatic scanning (HTTP \(fetched.statusCode)), possibly with a login or human check. Neko Loader does not bypass those — open it in the built-in browser and tap the download there.")
            }
            if fetched.statusCode == 429 {
                throw NekoConverterError.needsBrowser(url, reason:
                    "This site is rate-limiting requests (HTTP 429). Wait a bit and refresh, or open it in the built-in browser.")
            }
            throw NekoConverterError.httpStatus(fetched.statusCode, url)
        }

        let text = String(decoding: fetched.data, as: UTF8.self)
        let sniff = text.drop(while: { $0 == "\u{FEFF}" || $0.isWhitespace }).prefix(512).lowercased()

        if sniff.hasPrefix("{") || sniff.hasPrefix("[") {
            if fetched.truncated { throw NekoConverterError.responseTooLarge(url) }
            return try convertJSON(data: fetched.data, url: url)
        }
        if sniff.hasPrefix("<?xml") || sniff.hasPrefix("<rss") || sniff.hasPrefix("<feed")
            || sniff.hasPrefix("<urlset") || sniff.hasPrefix("<sitemapindex") {
            return try await convertXML(text: text, url: url, allowCrawl: allowCrawl)
        }
        // Default: treat as HTML (also covers mislabelled content types).
        return try await convertHTML(html: text, url: url, allowCrawl: allowCrawl)
    }

    // MARK: Direct .ipa / manifest

    private func convertDirectIPA(_ url: URL, pageMeta: NekoSourceMeta?) async throws -> NekoConversionResult {
        // Best-effort HEAD for size / final URL. A blocked HEAD does not
        // invalidate an obvious .ipa link; Install will surface real errors.
        var finalURL = url
        var size: Int64?
        if let head = try? await headRequest(url) {
            finalURL = head.finalURL
            size = head.contentLength
            if head.statusCode == 401 || head.statusCode == 403 {
                warnings.append("The server blocked a size check (HTTP \(head.statusCode)); the download itself may still work, or may need the browser.")
            }
        }
        let name = pageMeta?.name ?? Self.prettyName(fromFilename: Self.filename(for: finalURL))
        let candidate = NekoCandidateApp(
            name: name,
            iconURL: pageMeta?.iconURL,
            version: Self.extractVersion(from: Self.filename(for: finalURL)),
            sizeBytes: size,
            downloadURL: finalURL,
            confidence: 50
        )
        let meta = NekoSourceMeta(
            name: pageMeta?.name ?? (finalURL.host.map { "\($0) IPA" } ?? "Direct IPA"),
            subtitle: "Direct IPA link",
            iconURL: pageMeta?.iconURL,
            website: pageMeta?.website
        )
        return try buildResult(candidates: [candidate], meta: meta, kind: .directIPA, finalURL: finalURL)
    }

    /// itms-services://?action=download-manifest&url=<plist URL>
    /// The manifest plist itself is public metadata: title, bundle ID,
    /// version and the real .ipa asset URL. No bypass involved.
    private func convertManifestLink(_ url: URL) async throws -> NekoConversionResult {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let manifestValue = components.queryItems?.first(where: { $0.name == "url" })?.value,
              let manifestURL = URL(string: manifestValue),
              ["http", "https"].contains((manifestURL.scheme ?? "").lowercased()) else {
            throw NekoConverterError.invalidURL(url.absoluteString)
        }
        let fetched = try await fetchCapped(manifestURL)
        guard (200...299).contains(fetched.statusCode) else {
            throw NekoConverterError.httpStatus(fetched.statusCode, manifestURL)
        }
        guard let plist = try? PropertyListSerialization.propertyList(from: fetched.data, format: nil),
              let root = plist as? [String: Any],
              let items = root["items"] as? [[String: Any]],
              let item = items.first else {
            throw NekoConverterError.malformedSource(manifestURL, detail: "That install link's manifest could not be read.")
        }
        let metadata = item["metadata"] as? [String: Any] ?? [:]
        let assets = item["assets"] as? [[String: Any]] ?? []
        guard let package = assets.first(where: { ($0["kind"] as? String) == "software-package" }),
              let packageURLString = package["url"] as? String,
              let packageURL = URL(string: packageURLString) else {
            throw NekoConverterError.malformedSource(manifestURL, detail: "That install manifest has no downloadable IPA asset.")
        }
        let candidate = NekoCandidateApp(
            name: metadata["title"] as? String,
            bundleIdentifier: metadata["bundle-identifier"] as? String,
            version: metadata["bundle-version"] as? String,
            downloadURL: packageURL,
            confidence: 90
        )
        let meta = NekoSourceMeta(name: (metadata["title"] as? String) ?? "Install Link",
                                  subtitle: "Converted from an install manifest")
        return try buildResult(candidates: [candidate], meta: meta, kind: .directIPA, finalURL: manifestURL)
    }

    // MARK: JSON (AltStore passthrough + generic API)

    private func convertJSON(data: Data, url: URL) throws -> NekoConversionResult {
        guard let object = try? JSONSerialization.jsonObject(with: data) else {
            throw NekoConverterError.malformedSource(url, detail: "That URL returned JSON that could not be parsed.")
        }

        // Real AltStore/SideStore source? Validate the same minimum the
        // existing decoder needs, then pass the original bytes through so
        // nothing (news, featured apps, extra fields) is lost.
        if let dict = object as? [String: Any],
           let name = dict["name"] as? String, !name.isEmpty,
           let apps = dict["apps"] as? [[String: Any]] {
            let validApps = apps.filter { app in
                guard let appName = app["name"] as? String, !appName.isEmpty,
                      let bundle = app["bundleIdentifier"] as? String, !bundle.isEmpty else { return false }
                if let download = app["downloadURL"] as? String, !download.isEmpty { return true }
                if let versions = app["versions"] as? [[String: Any]] {
                    return versions.contains {
                        ($0["version"] as? String)?.isEmpty == false
                            && ($0["downloadURL"] as? String)?.isEmpty == false
                    }
                }
                return false
            }
            guard !validApps.isEmpty else {
                throw NekoConverterError.malformedSource(url, detail:
                    "That looks like an AltStore/SideStore source, but none of its apps has a name, bundle ID and download URL Neko Loader can use.")
            }
            if validApps.count < apps.count {
                warnings.append("\(apps.count - validApps.count) app(s) in this source are missing required fields and will not appear.")
            }
            return NekoConversionResult(sourceJSONData: data, kind: .altStoreJSON, finalURL: url,
                                        sourceName: name, appCount: validApps.count,
                                        warnings: warnings, convertedAt: Date())
        }

        // Generic API JSON: walk objects/arrays looking for .ipa download
        // fields with sibling name/version/icon metadata.
        var candidates: [NekoCandidateApp] = []
        collectJSONCandidates(object, baseURL: url, inheritedName: nil, inheritedVersion: nil,
                              depth: 0, into: &candidates)
        guard !candidates.isEmpty else {
            throw NekoConverterError.noAppsFound(url, detail:
                "That URL returned JSON, but no IPA download links were found in it. If it is an AltStore/SideStore source, check that it has a name and an apps list.")
        }
        let meta = NekoSourceMeta(name: url.host ?? "API Source", subtitle: "Converted from a JSON API", website: url)
        return try buildResult(candidates: candidates, meta: meta, kind: .apiJSON, finalURL: url)
    }

    private func collectJSONCandidates(_ node: Any, baseURL: URL, inheritedName: String?,
                                       inheritedVersion: String?, depth: Int,
                                       into candidates: inout [NekoCandidateApp]) {
        guard depth <= 7, candidates.count < config.maxApps * 2 else { return }
        if let array = node as? [Any] {
            for element in array {
                collectJSONCandidates(element, baseURL: baseURL, inheritedName: inheritedName,
                                      inheritedVersion: inheritedVersion, depth: depth + 1, into: &candidates)
            }
            return
        }
        guard let dict = node as? [String: Any] else { return }

        let name = Self.firstString(in: dict, keys: ["name", "title", "appName", "app_name", "displayName"]) ?? inheritedName
        let version = Self.firstString(in: dict, keys: ["version", "tag_name", "tagName", "releaseVersion", "softwareVersion"])
            .map { $0.hasPrefix("v") ? String($0.dropFirst()) : $0 } ?? inheritedVersion

        let downloadKeys = ["downloadURL", "downloadUrl", "download_url", "browser_download_url",
                            "ipaURL", "ipaUrl", "ipa_url", "installURL", "installUrl",
                            "url", "link", "href", "file", "fileURL", "fileUrl"]
        for key in downloadKeys {
            guard let value = dict[key] as? String,
                  let resolved = Self.resolve(value, baseURL: baseURL),
                  Self.isIPADownloadURL(resolved) else { continue }
            let sizeValue = dict["size"] ?? dict["fileSize"] ?? dict["file_size"]
            candidates.append(NekoCandidateApp(
                name: name,
                bundleIdentifier: Self.firstString(in: dict, keys: ["bundleIdentifier", "bundleId", "bundle_id", "bundleID"]),
                developerName: Self.firstString(in: dict, keys: ["developerName", "developer", "author", "publisher"]),
                subtitle: Self.firstString(in: dict, keys: ["subtitle", "tagline"]),
                description: Self.firstString(in: dict, keys: ["localizedDescription", "description", "desc", "body", "notes"]),
                iconURL: Self.firstString(in: dict, keys: ["iconURL", "iconUrl", "icon", "logo", "image", "thumbnail"])
                    .flatMap { Self.resolve($0, baseURL: baseURL) },
                version: version ?? Self.extractVersion(from: Self.filename(for: resolved)),
                sizeBytes: (sizeValue as? NSNumber)?.int64Value,
                downloadURL: resolved,
                isBeta: (dict["beta"] as? Bool) ?? false,
                confidence: 70
            ))
            break // one download per object; siblings are handled by recursion
        }

        for value in dict.values {
            collectJSONCandidates(value, baseURL: baseURL, inheritedName: name,
                                  inheritedVersion: version, depth: depth + 1, into: &candidates)
        }
    }

    // MARK: GitHub releases

    private static func gitHubRepo(from url: URL) -> (owner: String, repo: String)? {
        guard let host = url.host?.lowercased(), host == "github.com" || host == "www.github.com" else { return nil }
        let parts = url.path.split(separator: "/").map(String.init)
        guard parts.count == 2 else { return nil }
        let reserved: Set<String> = ["features", "topics", "explore", "marketplace", "sponsors", "settings", "login", "join"]
        guard !reserved.contains(parts[0].lowercased()) else { return nil }
        return (parts[0], parts[1].hasSuffix(".git") ? String(parts[1].dropLast(4)) : parts[1])
    }

    private func convertGitHubReleases(owner: String, repo: String, pageURL: URL) async throws -> NekoConversionResult? {
        guard let apiURL = URL(string: "https://api.github.com/repos/\(owner)/\(repo)/releases?per_page=10") else { return nil }
        let fetched = try await fetchCapped(apiURL)
        if fetched.statusCode == 403 || fetched.statusCode == 429 {
            warnings.append("GitHub's public API rate limit was hit; try again later for release assets.")
            return nil
        }
        guard (200...299).contains(fetched.statusCode),
              let releases = (try? JSONSerialization.jsonObject(with: fetched.data)) as? [[String: Any]] else {
            return nil
        }
        var candidates: [NekoCandidateApp] = []
        for release in releases {
            let tag = (release["tag_name"] as? String) ?? ""
            let version = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
            let isPrerelease = (release["prerelease"] as? Bool) ?? false
            let assets = release["assets"] as? [[String: Any]] ?? []
            for asset in assets {
                guard let download = asset["browser_download_url"] as? String,
                      let downloadURL = URL(string: download),
                      Self.isIPADownloadURL(downloadURL) else { continue }
                candidates.append(NekoCandidateApp(
                    name: Self.prettyName(fromFilename: (asset["name"] as? String) ?? Self.filename(for: downloadURL)),
                    developerName: owner,
                    description: release["body"] as? String,
                    version: version.isEmpty ? Self.extractVersion(from: Self.filename(for: downloadURL)) : version,
                    releaseDate: Self.parseDate(release["published_at"] as? String),
                    sizeBytes: (asset["size"] as? NSNumber)?.int64Value,
                    downloadURL: downloadURL,
                    isBeta: isPrerelease,
                    confidence: 80
                ))
            }
            // Latest release with IPAs is enough for a catalog entry per asset
            // name; older releases would duplicate the same app. Keep only
            // the first release that produced candidates.
            if !candidates.isEmpty { break }
        }
        guard !candidates.isEmpty else { return nil }
        let meta = NekoSourceMeta(name: "\(owner)/\(repo)", subtitle: "GitHub releases", website: pageURL)
        return try buildResult(candidates: candidates, meta: meta, kind: .gitHubReleases, finalURL: pageURL)
    }

    // MARK: XML (RSS / Atom / sitemap)

    private func convertXML(text: String, url: URL, allowCrawl: Bool) async throws -> NekoConversionResult {
        let lower = text.lowercased()
        if lower.contains("<urlset") || lower.contains("<sitemapindex") {
            return try await convertSitemap(text: text, url: url, allowCrawl: allowCrawl)
        }
        // RSS <item> / Atom <entry>
        var candidates: [NekoCandidateApp] = []
        var detailURLs: [URL] = []
        let blocks = Self.regexCaptures(#"<(?:item|entry)\b[^>]*>(.*?)</(?:item|entry)>"#, in: text)
        for block in blocks.prefix(100) {
            guard let body = block.first ?? nil else { continue }
            let title = Self.xmlTagText("title", in: body)
            let link = Self.xmlTagText("link", in: body)
                ?? Self.firstCapture(#"<link[^>]+href\s*=\s*"([^"]+)""#, in: body)
            let enclosure = Self.firstCapture(#"<enclosure[^>]+url\s*=\s*"([^"]+)""#, in: body)
                ?? Self.firstCapture(#"<media:content[^>]+url\s*=\s*"([^"]+)""#, in: body)
            let image = Self.firstCapture(#"<media:thumbnail[^>]+url\s*=\s*"([^"]+)""#, in: body)
            let description = Self.xmlTagText("description", in: body) ?? Self.xmlTagText("summary", in: body)
            let date = Self.parseDate(Self.xmlTagText("pubDate", in: body) ?? Self.xmlTagText("updated", in: body))

            if let enclosure, let resolved = Self.resolve(Self.decodeEntities(enclosure), baseURL: url),
               Self.isIPADownloadURL(resolved) {
                candidates.append(NekoCandidateApp(
                    name: title.map(Self.cleanText),
                    description: description.map(Self.cleanText),
                    iconURL: image.flatMap { Self.resolve(Self.decodeEntities($0), baseURL: url) },
                    version: title.flatMap { Self.extractVersion(from: $0) }
                        ?? Self.extractVersion(from: Self.filename(for: resolved)),
                    releaseDate: date,
                    downloadURL: resolved,
                    confidence: 75
                ))
            } else if let link, let resolved = Self.resolve(Self.decodeEntities(link), baseURL: url),
                      Self.sameHost(resolved, url) {
                detailURLs.append(resolved)
            }
        }

        let feedTitle = Self.xmlTagText("title", in: String(text.prefix(4000))).map(Self.cleanText)
        if candidates.isEmpty, allowCrawl, !detailURLs.isEmpty {
            let crawled = try await crawlDetailPages(detailURLs, seedURL: url)
            candidates = crawled.candidates
            if !candidates.isEmpty {
                let meta = NekoSourceMeta(name: feedTitle ?? url.host ?? "Feed Source",
                                          subtitle: "Converted from a feed", website: url)
                return try buildResult(candidates: candidates, meta: meta, kind: .rssFeed, finalURL: url)
            }
        }
        guard !candidates.isEmpty else {
            throw NekoConverterError.noAppsFound(url, detail:
                "That feed contains no IPA downloads Neko Loader could find. Open it in the built-in browser instead.")
        }
        let meta = NekoSourceMeta(name: feedTitle ?? url.host ?? "Feed Source",
                                  subtitle: "Converted from a feed", website: url)
        return try buildResult(candidates: candidates, meta: meta, kind: .rssFeed, finalURL: url)
    }

    private func convertSitemap(text: String, url: URL, allowCrawl: Bool) async throws -> NekoConversionResult {
        let locations = Self.regexCaptures(#"<loc>\s*([^<\s]+)\s*</loc>"#, in: text)
            .compactMap { $0.first ?? nil }
            .compactMap { Self.resolve(Self.decodeEntities($0), baseURL: url) }
        // Nested sitemaps first (one level), then likely app/detail pages.
        var pageURLs: [URL] = []
        for location in locations {
            if location.pathExtension.lowercased() == "xml", allowCrawl, pagesScanned < config.maxPagesToScan {
                if let fetched = try? await fetchCapped(location), (200...299).contains(fetched.statusCode) {
                    let nested = String(decoding: fetched.data, as: UTF8.self)
                    pageURLs.append(contentsOf: Self.regexCaptures(#"<loc>\s*([^<\s]+)\s*</loc>"#, in: nested)
                        .compactMap { $0.first ?? nil }
                        .compactMap { Self.resolve(Self.decodeEntities($0), baseURL: location) })
                }
            } else {
                pageURLs.append(location)
            }
        }
        let scored = pageURLs
            .filter { Self.sameHost($0, url) && !Self.isAssetURL($0) }
            .sorted { Self.detailLinkScore($0, anchorText: "") > Self.detailLinkScore($1, anchorText: "") }
        let crawled = try await crawlDetailPages(Array(scored.prefix(config.maxPagesToScan)), seedURL: url)
        guard !crawled.candidates.isEmpty else {
            throw NekoConverterError.noAppsFound(url, detail:
                "That sitemap was scanned, but no public IPA download links were found on its pages. Open the site in the built-in browser instead.")
        }
        let meta = NekoSourceMeta(name: url.host ?? "Website Source",
                                  subtitle: "Converted from a sitemap", website: url)
        return try buildResult(candidates: crawled.candidates, meta: meta, kind: .sitemap, finalURL: url)
    }

    // MARK: HTML catalog parsing + bounded crawl

    private struct PageParse {
        var meta = NekoSourceMeta()
        var candidates: [NekoCandidateApp] = []
        var detailURLs: [URL] = []
        var nextPageURL: URL?
        var feedURLs: [URL] = []
        var alternateJSONURLs: [URL] = []
        var looksLikeLogin = false
        var looksLikeCaptcha = false
        var looksLikeAccountGate = false
        /// Non-.ipa download endpoints to HEAD-verify in async context
        /// (parseHTMLPage itself is synchronous).
        var pendingDownloadEndpoints: [(url: URL, anchorText: String, location: Int)] = []
    }

    private func convertHTML(html: String, url: URL, allowCrawl: Bool) async throws -> NekoConversionResult {
        let landing = parseHTMLPage(html: html, url: url)
        var candidates = landing.candidates
        // HEAD-verify non-.ipa download endpoints (bounded budget).
        candidates.append(contentsOf: await verifyDownloadEndpoints(
            landing.pendingDownloadEndpoints.map { (url: $0.url, anchorText: $0.anchorText) },
            pageMeta: landing.meta))
        var meta = landing.meta
        if meta.name == nil { meta.name = url.host }
        meta.website = meta.website ?? url

        if allowCrawl {
            // 1) A declared AltStore/JSON alternate or feed is higher quality
            //    than scraping: try those before crawling detail pages.
            for alternate in landing.alternateJSONURLs.prefix(2) where candidates.isEmpty {
                if let fetched = try? await fetchCapped(alternate), (200...299).contains(fetched.statusCode),
                   let result = try? await convertFetched(fetched, originalURL: alternate, allowCrawl: false) {
                    return result
                }
            }
            for feed in landing.feedURLs.prefix(2) where candidates.count < 3 {
                if let fetched = try? await fetchCapped(feed), (200...299).contains(fetched.statusCode),
                   let result = try? await convertFetched(fetched, originalURL: feed, allowCrawl: true) {
                    // Feed catalog replaces a thin landing-page scrape.
                    if result.appCount > candidates.count { return result }
                }
            }

            // 2) Detail pages + pagination, same host, within budget. This
            //    is where most catalog sites keep name/icon/version/download.
            var queue = landing.detailURLs
            if let next = landing.nextPageURL { queue.append(next) }
            let crawled = try await crawlDetailPages(queue, seedURL: url, seedMeta: meta)
            candidates.append(contentsOf: crawled.candidates)
            if meta.iconURL == nil { meta.iconURL = crawled.meta.iconURL }

            // 3) Still nothing: a few well-known public endpoints on the same
            //    origin (bounded, only on total failure).
            if candidates.isEmpty {
                if let result = try await probeWellKnownEndpoints(originOf: url) {
                    return result
                }
            }
        }

        guard !candidates.isEmpty else {
            if landing.looksLikeCaptcha {
                throw NekoConverterError.needsBrowser(url, reason:
                    "This site shows a human check (captcha) before downloads. Neko Loader does not bypass captchas — open it in the built-in browser and complete the check there; tapped IPA downloads will be detected.")
            }
            if landing.looksLikeLogin || landing.looksLikeAccountGate {
                throw NekoConverterError.needsBrowser(url, reason:
                    "This site keeps its downloads behind an account, so no installable repo JSON could be built from its public pages. Neko Loader does not log in or bypass account, VIP, or paywall gates. You can open the site in the built-in browser, sign in there yourself, and tapped IPA downloads will be detected.")
            }
            throw NekoConverterError.noAppsFound(url, detail:
                "No public IPA download links were found on that page (\(pagesScanned) page(s) scanned). The downloads may be hidden behind buttons, login, or scripts. Open it in the built-in browser — tapped IPA downloads will be detected there.")
        }

        if meta.subtitle == nil { meta.subtitle = "Converted from website" }
        return try buildResult(candidates: candidates, meta: meta, kind: .websiteCatalog, finalURL: url)
    }

    /// Fetches detail/catalog pages (same host, robots-aware, capped) and
    /// collects their candidates. Pagination links found en route are queued.
    private func crawlDetailPages(_ initial: [URL], seedURL: URL,
                                  seedMeta: NekoSourceMeta? = nil) async throws
        -> (candidates: [NekoCandidateApp], meta: NekoSourceMeta) {
        var candidates: [NekoCandidateApp] = []
        var meta = seedMeta ?? NekoSourceMeta()
        var queue = initial
        var index = 0
        await loadRobotsIfNeeded(for: seedURL)

        while index < queue.count {
            if Date() > deadline { throw NekoConverterError.timedOut }
            if pagesScanned >= config.maxPagesToScan { break }
            let pageURL = queue[index]; index += 1
            let key = Self.visitKey(pageURL)
            // Same-host only (a user-pasted LAN host may crawl itself;
            // a public page can never bounce the crawler onto a LAN host
            // because that would be a different host).
            guard !visited.contains(key),
                  Self.sameHost(pageURL, seedURL),
                  !isDisallowedByRobots(pageURL) else { continue }
            visited.insert(key)

            guard let fetched = try? await fetchCapped(pageURL),
                  (200...299).contains(fetched.statusCode) else { continue }
            let text = String(decoding: fetched.data, as: UTF8.self)
            let sniff = text.drop(while: { $0.isWhitespace }).prefix(64).lowercased()
            if sniff.hasPrefix("{") || sniff.hasPrefix("[") {
                if let result = try? convertJSON(data: fetched.data, url: fetched.finalURL),
                   let apps = Self.candidates(fromGeneratedJSON: result.sourceJSONData, baseURL: fetched.finalURL) {
                    candidates.append(contentsOf: apps)
                }
                continue
            }
            let page = parseHTMLPage(html: text, url: fetched.finalURL)
            var pageCandidates = page.candidates
            pageCandidates.append(contentsOf: await verifyDownloadEndpoints(
                page.pendingDownloadEndpoints.map { (url: $0.url, anchorText: $0.anchorText) },
                pageMeta: page.meta))
            // Detail page: its own title/icon describe its downloads best.
            let enriched = pageCandidates.map { candidate -> NekoCandidateApp in
                var copy = candidate
                if copy.name == nil || copy.confidence < 60 { copy.name = page.meta.name ?? copy.name }
                if copy.iconURL == nil { copy.iconURL = page.meta.iconURL }
                if copy.description == nil { copy.description = page.meta.description }
                copy.confidence = max(copy.confidence, 65)
                return copy
            }
            candidates.append(contentsOf: enriched)
            if meta.iconURL == nil { meta.iconURL = page.meta.iconURL }
            if let next = page.nextPageURL, !visited.contains(Self.visitKey(next)) {
                queue.append(next)
            }
            // One more level of detail links only while budget remains and
            // we have found nothing yet (category -> app pages).
            if candidates.isEmpty {
                queue.append(contentsOf: page.detailURLs.prefix(8))
            }
        }
        return (candidates, meta)
    }

    private func probeWellKnownEndpoints(originOf url: URL) async throws -> NekoConversionResult? {
        guard let scheme = url.scheme, let host = url.host else { return nil }
        let origin = "\(scheme)://\(host)\(url.port.map { ":\($0)" } ?? "")"
        let paths = ["/source.json", "/apps.json", "/altstore.json", "/feed.xml", "/rss.xml", "/sitemap.xml"]
        for path in paths {
            if Date() > deadline { throw NekoConverterError.timedOut }
            guard let probeURL = URL(string: origin + path),
                  Self.visitKey(probeURL) != Self.visitKey(url) else { continue }
            guard let fetched = try? await fetchCapped(probeURL),
                  (200...299).contains(fetched.statusCode) else { continue }
            // Only accept a probe that really parses into apps; a soft-404
            // HTML page must not turn into a bogus catalog.
            if let result = try? await convertFetched(fetched, originalURL: probeURL, allowCrawl: true),
               result.appCount > 0 {
                warnings.append("Found a public catalog endpoint at \(path).")
                return result
            }
        }
        return nil
    }

    /// Parses one HTML page: metadata (title/OpenGraph/JSON-LD/favicon),
    /// direct .ipa anchors, verifiable download endpoints, detail links,
    /// pagination, feed/JSON alternates, login/captcha markers.
    private func parseHTMLPage(html: String, url: URL) -> PageParse {
        var page = PageParse()
        pagesScanned += 1
        visited.insert(Self.visitKey(url))

        // --- Metadata ---
        let title = Self.firstCapture(#"<title[^>]*>(.*?)</title>"#, in: html).map(Self.cleanText)
        var og: [String: String] = [:]
        var metaDescription: String?
        for tag in Self.regexCaptures(#"(<meta\b[^>]*>)"#, in: html).compactMap({ $0.first ?? nil }) {
            let key = (Self.attribute("property", in: tag) ?? Self.attribute("name", in: tag))?.lowercased()
            guard let key, let content = Self.attribute("content", in: tag) else { continue }
            if key.hasPrefix("og:") || key.hasPrefix("twitter:") { og[key] = Self.decodeEntities(content) }
            if key == "description" { metaDescription = Self.decodeEntities(content) }
        }
        page.meta.name = og["og:site_name"] ?? og["og:title"] ?? title
        page.meta.description = og["og:description"] ?? metaDescription
        page.meta.headerURL = (og["og:image"] ?? og["twitter:image"]).flatMap { Self.resolve($0, baseURL: url) }
        page.meta.iconURL = page.meta.headerURL
        page.meta.website = og["og:url"].flatMap { Self.resolve($0, baseURL: url) }

        // <link> tags: favicon, feeds, JSON alternates, canonical, next.
        for tag in Self.regexCaptures(#"(<link\b[^>]*>)"#, in: html).compactMap({ $0.first ?? nil }) {
            let rel = (Self.attribute("rel", in: tag) ?? "").lowercased()
            let type = (Self.attribute("type", in: tag) ?? "").lowercased()
            guard let href = Self.attribute("href", in: tag),
                  let resolved = Self.resolve(Self.decodeEntities(href), baseURL: url) else { continue }
            if rel.contains("apple-touch-icon") || rel == "icon" || rel.contains("shortcut icon") {
                if page.meta.iconURL == nil || rel.contains("apple-touch-icon") { page.meta.iconURL = resolved }
            } else if rel.contains("alternate"), type.contains("rss") || type.contains("atom") {
                page.feedURLs.append(resolved)
            } else if rel.contains("alternate"), type.contains("json") {
                page.alternateJSONURLs.append(resolved)
            } else if rel == "next" {
                page.nextPageURL = resolved
            }
        }
        if page.meta.iconURL == nil, let host = url.host, let scheme = url.scheme {
            page.meta.iconURL = URL(string: "\(scheme)://\(host)/favicon.ico")
        }

        // --- JSON-LD (SoftwareApplication / MobileApplication / Product) ---
        var jsonLDApps: [NekoCandidateApp] = []
        var jsonLDName: String?
        for script in Self.regexCaptures(#"<script[^>]+type\s*=\s*"application/ld\+json"[^>]*>(.*?)</script>"#, in: html)
            .compactMap({ $0.first ?? nil }) {
            guard let data = Self.decodeEntities(script).data(using: .utf8),
                  let object = try? JSONSerialization.jsonObject(with: data) else { continue }
            collectJSONLDCandidates(object, baseURL: url, depth: 0, into: &jsonLDApps, pageName: &jsonLDName)
        }
        page.candidates.append(contentsOf: jsonLDApps)
        if let jsonLDName, page.candidates.count == jsonLDApps.count, !jsonLDApps.isEmpty {
            // Single-app detail page: JSON-LD name is the app, not the site.
            page.meta.name = page.meta.name ?? jsonLDName
        }

        // --- Anchors ---
        let headings = Self.positionedCaptures(#"<h[1-4]\b[^>]*>(.*?)</h[1-4]>"#, in: html)
            .map { (location: $0.location, text: Self.cleanText($0.text)) }
            .filter { !$0.text.isEmpty }
        let images = Self.positionedTags(#"<img\b[^>]*>"#, in: html).compactMap { entry -> (location: Int, url: URL)? in
            let src = Self.attribute("src", in: entry.text) ?? Self.attribute("data-src", in: entry.text)
            guard let src, let resolved = Self.resolve(Self.decodeEntities(src), baseURL: url),
                  !Self.isTrackingPixel(resolved) else { return nil }
            return (entry.location, resolved)
        }

        var detailScored: [(url: URL, score: Int)] = []
        var verifiableEndpoints: [(url: URL, anchorText: String, location: Int)] = []
        let anchors = Self.positionedAnchors(in: html)
        for anchor in anchors.prefix(config.maxAnchorsPerPage) {
            guard let resolved = Self.resolve(Self.decodeEntities(anchor.href), baseURL: url),
                  ["http", "https"].contains((resolved.scheme ?? "").lowercased()) else { continue }
            let anchorText = Self.cleanText(anchor.innerHTML)

            if Self.isIPADownloadURL(resolved) {
                let nearby = Self.nearbyText(in: html, around: anchor.location)
                let heading = headings.last(where: { $0.location < anchor.location && anchor.location - $0.location < 6000 })?.text
                let image = images.last(where: { $0.location < anchor.location && anchor.location - $0.location < 6000 })?.url
                page.candidates.append(NekoCandidateApp(
                    name: Self.appName(anchorText: anchorText, heading: heading,
                                       pageTitle: page.meta.name, downloadURL: resolved),
                    bundleIdentifier: Self.extractBundleIdentifier(from: nearby),
                    description: nil,
                    iconURL: image,
                    version: Self.extractVersion(from: Self.filename(for: resolved))
                        ?? Self.extractVersion(from: anchorText)
                        ?? Self.extractVersion(from: nearby),
                    sizeBytes: Self.extractSizeBytes(from: nearby),
                    downloadURL: resolved,
                    isBeta: nearby.lowercased().contains("beta") || anchorText.lowercased().contains("beta"),
                    confidence: heading != nil ? 60 : 45
                ))
                continue
            }

            if Self.looksLikeDownloadEndpoint(resolved, anchorText: anchorText) {
                verifiableEndpoints.append((resolved, anchorText, anchor.location))
                continue
            }

            let lowerText = anchorText.lowercased()
            if page.nextPageURL == nil,
               ["next", "next page", "›", "»", "load more"].contains(lowerText),
               Self.sameHost(resolved, url) {
                page.nextPageURL = resolved
                continue
            }
            guard Self.sameHost(resolved, url), !Self.isAssetURL(resolved),
                  !Self.isExcludedPath(resolved) else { continue }
            let score = Self.detailLinkScore(resolved, anchorText: anchorText)
            if score > 0 { detailScored.append((resolved, score)) }
        }

        page.detailURLs = Array(detailScored.sorted { $0.score > $1.score }
            .map(\.url).prefix(config.maxPagesToScan))
        page.pendingDownloadEndpoints = verifiableEndpoints

        let lowerHTML = html.lowercased()
        page.looksLikeCaptcha = Self.looksLikeCaptchaOrChallenge(html)
        page.looksLikeLogin = lowerHTML.contains("type=\"password\"") || lowerHTML.contains("type='password'")
        page.looksLikeAccountGate = Self.looksLikeAccountGate(lowerHTML)
        return page
    }

    private func collectJSONLDCandidates(_ node: Any, baseURL: URL, depth: Int,
                                         into candidates: inout [NekoCandidateApp],
                                         pageName: inout String?) {
        guard depth <= 6 else { return }
        if let array = node as? [Any] {
            for element in array {
                collectJSONLDCandidates(element, baseURL: baseURL, depth: depth + 1, into: &candidates, pageName: &pageName)
            }
            return
        }
        guard let dict = node as? [String: Any] else { return }
        let types = (dict["@type"] as? String) ?? ((dict["@type"] as? [String])?.joined(separator: " ") ?? "")
        let isAppType = ["SoftwareApplication", "MobileApplication", "WebApplication", "Product"]
            .contains(where: { types.contains($0) })
        if isAppType {
            let name = dict["name"] as? String
            if pageName == nil { pageName = name }
            let downloadValue = (dict["downloadUrl"] as? String) ?? (dict["installUrl"] as? String)
                ?? (dict["contentUrl"] as? String)
            if let downloadValue, let resolved = Self.resolve(downloadValue, baseURL: baseURL),
               Self.isIPADownloadURL(resolved) {
                let author = (dict["author"] as? [String: Any])?["name"] as? String
                    ?? (dict["publisher"] as? [String: Any])?["name"] as? String
                let imageValue = (dict["image"] as? String)
                    ?? ((dict["image"] as? [String])?.first)
                    ?? ((dict["image"] as? [String: Any])?["url"] as? String)
                candidates.append(NekoCandidateApp(
                    name: name,
                    bundleIdentifier: (dict["identifier"] as? String).flatMap {
                        Self.looksLikeBundleIdentifier($0) ? $0 : nil
                    },
                    developerName: author,
                    subtitle: dict["applicationCategory"] as? String,
                    description: dict["description"] as? String,
                    iconURL: imageValue.flatMap { Self.resolve($0, baseURL: baseURL) },
                    version: (dict["softwareVersion"] as? String) ?? (dict["version"] as? String),
                    releaseDate: Self.parseDate((dict["dateModified"] as? String) ?? (dict["datePublished"] as? String)),
                    sizeBytes: Self.parseFileSize(dict["fileSize"]),
                    downloadURL: resolved,
                    confidence: 85
                ))
            }
        }
        for value in dict.values {
            collectJSONLDCandidates(value, baseURL: baseURL, depth: depth + 1, into: &candidates, pageName: &pageName)
        }
    }

    // MARK: Merge + encode

    private func buildResult(candidates rawCandidates: [NekoCandidateApp], meta: NekoSourceMeta,
                             kind: NekoDetectedSourceKind, finalURL: URL) throws -> NekoConversionResult {
        // Merge duplicates by download URL (fragment-insensitive), keeping
        // the richest metadata; then by bundle+version for mirror links.
        var byDownload: [String: NekoCandidateApp] = [:]
        for candidate in rawCandidates {
            let key = Self.downloadKey(candidate.downloadURL)
            if let existing = byDownload[key] {
                byDownload[key] = Self.merged(existing, candidate)
            } else {
                byDownload[key] = candidate
            }
        }
        var merged = Array(byDownload.values)
        merged.sort { ($0.name ?? "") .localizedCaseInsensitiveCompare($1.name ?? "") == .orderedAscending }
        if merged.count > config.maxApps {
            warnings.append("Only the first \(config.maxApps) apps were kept from this site.")
            merged = Array(merged.prefix(config.maxApps))
        }
        guard !merged.isEmpty else {
            throw NekoConverterError.noAppsFound(finalURL, detail: "No IPA downloads were found.")
        }

        var synthesizedBundleIDs = false
        var unknownVersions = false
        let host = finalURL.host ?? "website"
        let apps: [NekoGeneratedApp] = merged.map { candidate in
            let name = Self.cleanText(candidate.name ?? Self.prettyName(fromFilename: Self.filename(for: candidate.downloadURL)))
            var bundle = candidate.bundleIdentifier
            if bundle == nil || !Self.looksLikeBundleIdentifier(bundle!) {
                synthesizedBundleIDs = true
                // Stable across refreshes: host + app slug + path hash
                // (query strings / signed tokens are excluded on purpose).
                let slug = Self.slug(name)
                let pathHash = Self.fnv1aHex(host + candidate.downloadURL.path)
                bundle = "neko.website.\(Self.slug(host)).\(slug.isEmpty ? "app" : slug).\(pathHash)"
            }
            if candidate.version == nil { unknownVersions = true }
            return NekoGeneratedApp(
                name: name.isEmpty ? "Unknown App" : name,
                bundleIdentifier: bundle!,
                developerName: candidate.developerName.map(Self.cleanText),
                subtitle: candidate.subtitle.map(Self.cleanText),
                localizedDescription: candidate.description.map { String(Self.cleanText($0).prefix(4000)) },
                iconURL: candidate.iconURL?.absoluteString,
                tintColor: nil,
                screenshotURLs: candidate.screenshots.isEmpty ? nil : candidate.screenshots.map(\.absoluteString),
                beta: candidate.isBeta ? true : nil,
                versions: [NekoGeneratedVersion(
                    // Honest placeholder: install does not parse the version,
                    // and inventing "1.0" would fake update comparisons.
                    version: candidate.version ?? "Unknown",
                    buildNumber: candidate.buildNumber,
                    date: candidate.releaseDate.map(Self.iso8601String),
                    localizedDescription: nil,
                    downloadURL: candidate.downloadURL.absoluteString,
                    size: candidate.sizeBytes
                )]
            )
        }
        if synthesizedBundleIDs {
            warnings.append("Some bundle IDs were synthesized from the website because the real ones are only inside the IPA files; installed/update matching for those apps is approximate.")
        }
        if unknownVersions {
            warnings.append("Some apps do not publish a version on the website; they are shown as version \"Unknown\".")
        }
        warnings.append("Scanned \(pagesScanned) page(s); found \(apps.count) app(s).")

        let source = NekoGeneratedSource(
            name: meta.name.map(Self.cleanText) ?? host,
            identifier: "neko.website.\(Self.slug(host)).\(Self.fnv1aHex(finalURL.absoluteString))",
            subtitle: meta.subtitle,
            description: meta.description.map { String(Self.cleanText($0).prefix(2000)) },
            iconURL: meta.iconURL?.absoluteString,
            headerURL: meta.headerURL?.absoluteString,
            tintColor: nil,
            website: (meta.website ?? finalURL).absoluteString,
            apps: apps
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(source)
        return NekoConversionResult(sourceJSONData: data, kind: kind, finalURL: finalURL,
                                    sourceName: source.name, appCount: apps.count,
                                    warnings: warnings, convertedAt: Date())
    }

    private static func merged(_ a: NekoCandidateApp, _ b: NekoCandidateApp) -> NekoCandidateApp {
        var winner = a.confidence >= b.confidence ? a : b
        let loser = a.confidence >= b.confidence ? b : a
        if winner.name == nil { winner.name = loser.name }
        if winner.bundleIdentifier == nil { winner.bundleIdentifier = loser.bundleIdentifier }
        if winner.developerName == nil { winner.developerName = loser.developerName }
        if winner.subtitle == nil { winner.subtitle = loser.subtitle }
        if winner.description == nil { winner.description = loser.description }
        if winner.iconURL == nil { winner.iconURL = loser.iconURL }
        if winner.screenshots.isEmpty { winner.screenshots = loser.screenshots }
        if winner.version == nil { winner.version = loser.version }
        if winner.buildNumber == nil { winner.buildNumber = loser.buildNumber }
        if winner.releaseDate == nil { winner.releaseDate = loser.releaseDate }
        if winner.sizeBytes == nil { winner.sizeBytes = loser.sizeBytes }
        winner.isBeta = winner.isBeta || loser.isBeta
        return winner
    }

    /// Re-reads generated JSON back into candidates (used when a crawled
    /// detail URL turns out to be a JSON source/API).
    private static func candidates(fromGeneratedJSON data: Data, baseURL: URL) -> [NekoCandidateApp]? {
        guard let object = try? JSONSerialization.jsonObject(with: data),
              let dict = object as? [String: Any],
              let apps = dict["apps"] as? [[String: Any]] else { return nil }
        return apps.compactMap { app in
            let versions = app["versions"] as? [[String: Any]] ?? []
            let download = (versions.first?["downloadURL"] as? String) ?? (app["downloadURL"] as? String)
            guard let download, let resolved = resolve(download, baseURL: baseURL) else { return nil }
            return NekoCandidateApp(
                name: app["name"] as? String,
                bundleIdentifier: app["bundleIdentifier"] as? String,
                developerName: app["developerName"] as? String,
                subtitle: app["subtitle"] as? String,
                description: app["localizedDescription"] as? String,
                iconURL: (app["iconURL"] as? String).flatMap { resolve($0, baseURL: baseURL) },
                version: (versions.first?["version"] as? String) ?? (app["version"] as? String),
                sizeBytes: (versions.first?["size"] as? NSNumber)?.int64Value,
                downloadURL: resolved,
                confidence: 70
            )
        }
    }

    // MARK: Networking (capped, ephemeral, no cookies)

    private func fetchCapped(_ url: URL) async throws -> Fetched {
        if Date() > deadline { throw NekoConverterError.timedOut }
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        do {
            let (bytes, response) = try await session.bytes(for: request)
            let http = response as? HTTPURLResponse
            var data = Data()
            data.reserveCapacity(min(config.maxBytesPerPage, 262_144))
            var truncated = false
            for try await byte in bytes {
                if data.count >= config.maxBytesPerPage { truncated = true; break }
                data.append(byte)
                // Early exit: a zip/IPA body never needs downloading.
                if data.count == 4, data.starts(with: [0x50, 0x4B, 0x03, 0x04]),
                   (http?.mimeType?.contains("octet-stream") ?? false) || Self.isIPADownloadURL(response.url ?? url) {
                    break
                }
            }
            return Fetched(data: data,
                           finalURL: response.url ?? url,
                           statusCode: http?.statusCode ?? 200,
                           mimeType: http?.mimeType,
                           contentDisposition: http?.value(forHTTPHeaderField: "Content-Disposition"),
                           truncated: truncated)
        } catch let error as NekoConverterError {
            throw error
        } catch {
            throw NekoConverterError.network(Self.friendlyNetworkMessage(error, url: url))
        }
    }

    private struct HeadResult {
        var finalURL: URL
        var statusCode: Int
        var contentLength: Int64?
        var mimeType: String?
        var contentDisposition: String?
    }

    private func headRequest(_ url: URL) async throws -> HeadResult {
        var request = URLRequest(url: url)
        request.httpMethod = "HEAD"
        request.cachePolicy = .reloadIgnoringLocalCacheData
        let (_, response) = try await session.data(for: request)
        let http = response as? HTTPURLResponse
        let expectedLength = http?.expectedContentLength ?? -1
        return HeadResult(finalURL: response.url ?? url,
                          statusCode: http?.statusCode ?? 200,
                          contentLength: expectedLength > 0 ? expectedLength : nil,
                          mimeType: http?.mimeType,
                          contentDisposition: http?.value(forHTTPHeaderField: "Content-Disposition"))
    }

    /// Verifies non-.ipa "download" endpoints found on a page. Called by the
    /// async conversion paths after parseHTMLPage (parse itself stays sync),
    /// with an explicit per-conversion HEAD budget.
    private func verifyDownloadEndpoints(_ endpoints: [(url: URL, anchorText: String)],
                                 pageMeta: NekoSourceMeta) async -> [NekoCandidateApp] {
        var verified: [NekoCandidateApp] = []
        for endpoint in endpoints.prefix(config.maxDownloadVerifications) {
            if Date() > deadline { break }
            guard let head = try? await headRequest(endpoint.url),
                  (200...299).contains(head.statusCode) else { continue }
            let dispositionName = Self.dispositionFilename(head.contentDisposition)
            let isIPA = Self.isIPADownloadURL(head.finalURL)
                || dispositionName?.lowercased().hasSuffix(".ipa") == true
            guard isIPA else { continue }
            verified.append(NekoCandidateApp(
                name: Self.appName(anchorText: endpoint.anchorText, heading: nil,
                                   pageTitle: pageMeta.name, downloadURL: head.finalURL),
                iconURL: pageMeta.iconURL,
                version: Self.extractVersion(from: dispositionName ?? Self.filename(for: head.finalURL)),
                sizeBytes: head.contentLength,
                downloadURL: endpoint.url, // keep the page's URL; it may mint fresh signed links
                confidence: 55
            ))
        }
        return verified
    }

    private static func friendlyNetworkMessage(_ error: Error, url: URL) -> String {
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain {
            switch nsError.code {
            case NSURLErrorNotConnectedToInternet, NSURLErrorNetworkConnectionLost:
                return "No internet connection. Check Wi-Fi and try again."
            case NSURLErrorTimedOut:
                return "\(url.host ?? "The site") took too long to answer."
            case NSURLErrorCannotFindHost, NSURLErrorDNSLookupFailed:
                return "Could not find \(url.host ?? "that host"). Check the link for typos."
            case NSURLErrorSecureConnectionFailed, NSURLErrorServerCertificateUntrusted,
                 NSURLErrorServerCertificateHasBadDate, NSURLErrorServerCertificateHasUnknownRoot:
                return "The site's HTTPS certificate could not be verified, so scanning stopped."
            case NSURLErrorAppTransportSecurityRequiresSecureConnection:
                return "iOS blocked this plain-http site. Ask the site for an https link."
            default:
                break
            }
        }
        return error.localizedDescription
    }

    // MARK: robots.txt (simple, respectful)

    private func loadRobotsIfNeeded(for seedURL: URL) async {
        guard let host = seedURL.host, robotsLoadedForHost != host,
              let scheme = seedURL.scheme,
              let robotsURL = URL(string: "\(scheme)://\(host)\(seedURL.port.map { ":\($0)" } ?? "")/robots.txt") else { return }
        robotsLoadedForHost = host
        guard let fetched = try? await fetchCapped(robotsURL),
              (200...299).contains(fetched.statusCode) else { return }
        let text = String(decoding: fetched.data.prefix(100_000), as: UTF8.self)
        var appliesToUs = false
        for rawLine in text.split(separator: "\n") {
            let line = rawLine.split(separator: "#").first.map(String.init)?
                .trimmingCharacters(in: .whitespaces) ?? ""
            let lower = line.lowercased()
            if lower.hasPrefix("user-agent:") {
                let agent = line.dropFirst("user-agent:".count).trimmingCharacters(in: .whitespaces).lowercased()
                appliesToUs = agent == "*" || agent.contains("nekoloader")
            } else if appliesToUs, lower.hasPrefix("disallow:") {
                let path = line.dropFirst("disallow:".count).trimmingCharacters(in: .whitespaces)
                if !path.isEmpty { robotsDisallows.append(path) }
            }
        }
    }

    private func isDisallowedByRobots(_ url: URL) -> Bool {
        // The page the user explicitly pasted is always fetched once;
        // robots rules only limit additional crawling beyond it.
        robotsDisallows.contains { rule in
            rule == "/" || url.path.hasPrefix(rule)
        }
    }

    // MARK: URL / text helpers

    static func isIPADownloadURL(_ url: URL) -> Bool {
        if url.pathExtension.lowercased() == "ipa" { return true }
        let decoded = url.absoluteString.removingPercentEncoding ?? url.absoluteString
        // e.g. ?file=App.ipa or /download/App.ipa?token=…
        return decoded.lowercased().contains(".ipa?") || decoded.lowercased().contains(".ipa&")
            || decoded.lowercased().hasSuffix(".ipa")
    }

    static func looksLikeDownloadEndpoint(_ url: URL, anchorText: String) -> Bool {
        let haystack = (url.path + "?" + (url.query ?? "")).lowercased()
        let text = anchorText.lowercased()
        let urlHints = ["/download", "download=", "action=download", "/dl/", "getipa", "ipa-download"]
        let textHints = ["download ipa", "get ipa", "download .ipa", "install ipa"]
        return urlHints.contains(where: { haystack.contains($0) })
            || textHints.contains(where: { text.contains($0) })
    }

    static func dispositionFilename(_ disposition: String?) -> String? {
        guard let disposition else { return nil }
        if let star = firstCapture(#"filename\*\s*=\s*[^']*''([^;]+)"#, in: disposition) {
            return star.removingPercentEncoding ?? star
        }
        return firstCapture(#"filename\s*=\s*"?([^";]+)"?"#, in: disposition)
    }

    static func filename(for url: URL) -> String {
        let last = url.lastPathComponent.removingPercentEncoding ?? url.lastPathComponent
        if last.lowercased().hasSuffix(".ipa") { return last }
        if let query = url.query, let match = firstCapture(#"([\w.\- %]+\.ipa)"#, in: query.removingPercentEncoding ?? query) {
            return match
        }
        return last
    }

    static func prettyName(fromFilename filename: String) -> String {
        var name = filename
        if name.lowercased().hasSuffix(".ipa") { name = String(name.dropLast(4)) }
        name = name.replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
        // Drop trailing version/build noise: "App 1.2.3", "App v2", "App (1)"
        name = regexReplace(#"\s+v?\d+(\.\d+){1,3}\s*$"#, in: name, with: "")
        name = regexReplace(#"\s*\(\d+\)\s*$"#, in: name, with: "")
        name = cleanText(name)
        return name.isEmpty ? "Unknown App" : name
    }

    static func appName(anchorText: String, heading: String?, pageTitle: String?, downloadURL: URL) -> String {
        var cleaned = cleanText(anchorText)
        let noise = ["download", "get", "install", "free", "latest", "version", "ipa", ".ipa", "direct", "link", "now", "here", "click"]
        let words = cleaned.split(separator: " ").map(String.init)
            .filter { !noise.contains($0.lowercased().trimmingCharacters(in: .punctuationCharacters)) }
        cleaned = words.joined(separator: " ")
        if cleaned.count >= 2, cleaned.rangeOfCharacter(from: .letters) != nil {
            return String(cleaned.prefix(80))
        }
        if let heading, heading.count >= 2 { return String(cleanText(heading).prefix(80)) }
        // Page title is only a good app name on single-app detail pages;
        // callers enrich with it. Filename is the safest generic fallback.
        _ = pageTitle
        return prettyName(fromFilename: filename(for: downloadURL))
    }

    static func extractVersion(from text: String?) -> String? {
        guard let text, !text.isEmpty else { return nil }
        if let match = firstCapture(#"(?i)(?:version|ver\.?|v)\s*[:\-]?\s*(\d+\.\d+(?:\.\d+){0,2})"#, in: text) {
            return match
        }
        if let match = firstCapture(#"[\s_\-](\d+\.\d+(?:\.\d+){0,2})(?:[\s_\-.]|$)"#, in: text) {
            return match
        }
        return nil
    }

    static func extractSizeBytes(from text: String) -> Int64? {
        guard let groups = regexCaptures(#"(?i)(\d+(?:\.\d+)?)\s*(KB|MB|GB)\b"#, in: text).first,
              let numberText = groups.first ?? nil, let number = Double(numberText),
              let unit = (groups.count > 1 ? groups[1] : nil)?.uppercased() else { return nil }
        let multiplier: Double = unit == "GB" ? 1_000_000_000 : unit == "MB" ? 1_000_000 : 1_000
        return Int64(number * multiplier)
    }

    static func parseFileSize(_ value: Any?) -> Int64? {
        if let number = value as? NSNumber { return number.int64Value }
        if let string = value as? String {
            if let bytes = Int64(string) { return bytes }
            return extractSizeBytes(from: string)
        }
        return nil
    }

    static func extractBundleIdentifier(from text: String) -> String? {
        // Only trust an explicitly labelled bundle ID; a random reverse-DNS
        // string on the page is too easy to misattribute.
        guard let match = firstCapture(#"(?i)bundle\s*(?:id|identifier)\s*[:\-]?\s*([A-Za-z][\w\-]*(?:\.[\w\-]+){2,})"#, in: text),
              looksLikeBundleIdentifier(match) else { return nil }
        return match
    }

    static func looksLikeBundleIdentifier(_ value: String) -> Bool {
        let parts = value.split(separator: ".")
        guard parts.count >= 3, value.count <= 155 else { return false }
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-."))
        guard value.unicodeScalars.allSatisfy({ allowed.contains($0) }) else { return false }
        let fileExtensions: Set<String> = ["ipa", "zip", "png", "jpg", "jpeg", "gif", "html", "json", "xml", "plist", "dylib", "deb"]
        return !fileExtensions.contains(parts.last!.lowercased())
    }

    static func detailLinkScore(_ url: URL, anchorText: String) -> Int {
        let path = url.path.lowercased()
        let text = anchorText.lowercased()
        var score = 0
        if path.contains("ipa") || text.contains("ipa") { score += 5 }
        if path.contains("download") || text.contains("download") { score += 3 }
        if path.contains("/app") || path.contains("apps/") || path.contains("/game") { score += 2 }
        if path.split(separator: "/").count >= 2 { score += 1 }
        if anchorText.count >= 3 { score += 1 }
        return score
    }

    static func isExcludedPath(_ url: URL) -> Bool {
        let path = url.path.lowercased()
        let excluded = ["/login", "/signin", "/sign-in", "/register", "/signup", "/sign-up",
                        "/account", "/cart", "/checkout", "/wp-admin", "/wp-login",
                        "/privacy", "/terms", "/contact", "/about", "/tag/", "/author/"]
        return excluded.contains(where: { path.contains($0) })
    }

    static func isAssetURL(_ url: URL) -> Bool {
        let ext = url.pathExtension.lowercased()
        return ["png", "jpg", "jpeg", "gif", "webp", "svg", "ico", "css", "js", "json",
                "xml", "zip", "dmg", "apk", "mp4", "mp3", "pdf", "woff", "woff2", "ttf"].contains(ext)
    }

    static func isTrackingPixel(_ url: URL) -> Bool {
        let value = url.absoluteString.lowercased()
        return value.contains("pixel") || value.contains("1x1") || value.contains("spacer")
            || value.contains("analytics") || value.hasSuffix(".svg")
    }

    static func sameHost(_ a: URL, _ b: URL) -> Bool {
        func normalized(_ url: URL) -> String {
            var host = (url.host ?? "").lowercased()
            if host.hasPrefix("www.") { host = String(host.dropFirst(4)) }
            return host
        }
        let hostA = normalized(a), hostB = normalized(b)
        guard !hostA.isEmpty, !hostB.isEmpty else { return false }
        // Same site: identical host, or one is a subdomain of the
        // other (catalogs often live on app.example.com while the
        // pasted link is example.com). Sibling subdomains of a
        // shared parent are NOT followed.
        return hostA == hostB
            || hostA.hasSuffix("." + hostB)
            || hostB.hasSuffix("." + hostA)
    }

    static func isPrivateHost(_ host: String?) -> Bool {
        guard let host = host?.lowercased() else { return true }
        if host == "localhost" || host.hasSuffix(".local") || host == "::1" { return true }
        let parts = host.split(separator: ".").compactMap { Int($0) }
        guard parts.count == 4 else { return false }
        switch (parts[0], parts[1]) {
        case (10, _), (127, _), (192, 168), (169, 254): return true
        case (172, 16...31): return true
        default: return false
        }
    }

    static func resolve(_ value: String, baseURL: URL) -> URL? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.hasPrefix("javascript:"), !trimmed.hasPrefix("data:"),
              !trimmed.hasPrefix("#"), !trimmed.hasPrefix("mailto:"), !trimmed.hasPrefix("tel:") else { return nil }
        if let absolute = URL(string: trimmed), absolute.scheme != nil { return absolute }
        return URL(string: trimmed, relativeTo: baseURL)?.absoluteURL
    }

    static func visitKey(_ url: URL) -> String {
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.fragment = nil
        return (components?.url ?? url).absoluteString.lowercased()
    }

    static func downloadKey(_ url: URL) -> String {
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.fragment = nil
        return (components?.url ?? url).absoluteString
    }

    static func slug(_ value: String) -> String {
        let lowered = value.lowercased()
        let mapped = lowered.map { character -> Character in
            character.isLetter || character.isNumber ? character : "-"
        }
        var result = String(mapped)
        while result.contains("--") { result = result.replacingOccurrences(of: "--", with: "-") }
        return result.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }

    static func fnv1aHex(_ value: String) -> String {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in value.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01b3
        }
        return String(format: "%08x", UInt32(truncatingIfNeeded: hash))
    }

    static func parseDate(_ value: String?) -> Date? {
        guard let value, !value.isEmpty else { return nil }
        if let date = ISO8601DateFormatter().date(from: value) { return date }
        let formats = ["yyyy-MM-dd", "EEE, dd MMM yyyy HH:mm:ss Z", "EEE, dd MMM yyyy HH:mm:ss zzz",
                       "yyyy-MM-dd'T'HH:mm:ss", "MM/dd/yyyy"]
        for format in formats {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = format
            if let date = formatter.date(from: value) { return date }
        }
        return nil
    }

    static func iso8601String(_ date: Date) -> String {
        ISO8601DateFormatter().string(from: date)
    }

    static func firstString(in dict: [String: Any], keys: [String]) -> String? {
        for key in keys {
            if let value = dict[key] as? String, !value.trimmingCharacters(in: .whitespaces).isEmpty {
                return value
            }
            if let nested = dict[key] as? [String: Any], let name = nested["name"] as? String {
                return name
            }
        }
        return nil
    }

    static func looksLikeCaptchaOrChallenge(_ text: String) -> Bool {
        // Strong challenge-page signals only. Bare "g-recaptcha" /
        // "hcaptcha" / "turnstile" script tags also appear in the
        // login/register forms of perfectly public catalog pages
        // (verified on a forum-style catalog site), so they must not
        // by themselves label a page as captcha-blocked.
        let lower = text.lowercased()
        // Note: Cloudflare's challenge-platform script is embedded
        // in ordinary 200 pages too (verified on public catalog
        // sites), so it is not a marker either.
        let markers = ["cf-challenge-form", "verify you are human", "are you a robot",
                       "checking your browser", "attention required",
                       "just a moment", "enable javascript and cookies to continue"]
        return markers.contains(where: { lower.contains($0) })
    }

    /// Downloads appear to sit behind an account/membership: sign-in
    /// affordances plus download/install/membership wording, with no
    /// public IPA links found. Used only to explain an empty result
    /// honestly; never to attempt any login or bypass.
    static func looksLikeAccountGate(_ lowerHTML: String) -> Bool {
        let signIn = lowerHTML.contains("type=\"password\"")
            || lowerHTML.contains("type='password'")
            || lowerHTML.contains("sign in") || lowerHTML.contains("log in")
            || lowerHTML.contains("login") || lowerHTML.contains("register")
        let gated = lowerHTML.contains("download") || lowerHTML.contains("install")
            || lowerHTML.contains("vip") || lowerHTML.contains("premium")
            || lowerHTML.contains("member")
        return signIn && gated
    }

    // MARK: HTML/text primitives (regex-based; tolerant, dependency-free)

    static func cleanText(_ value: String) -> String {
        var text = decodeEntities(value)
        text = regexReplace(#"<[^>]+>"#, in: text, with: " ")
        text = regexReplace(#"\s+"#, in: text, with: " ")
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func decodeEntities(_ value: String) -> String {
        var text = value
        let named: [(String, String)] = [
            ("&amp;", "&"), ("&lt;", "<"), ("&gt;", ">"), ("&quot;", "\""),
            ("&#39;", "'"), ("&apos;", "'"), ("&nbsp;", " "), ("&hellip;", "…"),
            ("&mdash;", "—"), ("&ndash;", "–"), ("&rsquo;", "’"), ("&lsquo;", "‘"),
            ("&rdquo;", "”"), ("&ldquo;", "“"),
        ]
        for (entity, replacement) in named {
            text = text.replacingOccurrences(of: entity, with: replacement)
        }
        // Numeric entities &#123; / &#x1F600;
        if let regex = try? NSRegularExpression(pattern: #"&#(x[0-9A-Fa-f]+|\d+);"#) {
            let nsText = text as NSString
            var result = ""
            var lastEnd = 0
            for match in regex.matches(in: text, range: NSRange(location: 0, length: nsText.length)) {
                result += nsText.substring(with: NSRange(location: lastEnd, length: match.range.location - lastEnd))
                let code = nsText.substring(with: match.range(at: 1))
                let scalarValue = code.hasPrefix("x") ? UInt32(code.dropFirst(), radix: 16) : UInt32(code)
                if let scalarValue, let scalar = UnicodeScalar(scalarValue) {
                    result.append(Character(scalar))
                }
                lastEnd = match.range.location + match.range.length
            }
            result += nsText.substring(from: lastEnd)
            text = result
        }
        return text
    }

    static func attribute(_ name: String, in tag: String) -> String? {
        firstCapture("(?i)\\b\(name)\\s*=\\s*\"([^\"]*)\"", in: tag)
            ?? firstCapture("(?i)\\b\(name)\\s*=\\s*'([^']*)'", in: tag)
            ?? firstCapture("(?i)\\b\(name)\\s*=\\s*([^\\s>]+)", in: tag)
    }

    static func xmlTagText(_ tag: String, in text: String) -> String? {
        guard let raw = firstCapture("(?s)<\(tag)\\b[^>]*>(.*?)</\(tag)>", in: text) else { return nil }
        var value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("<![CDATA[") {
            value = value.replacingOccurrences(of: "<![CDATA[", with: "")
                .replacingOccurrences(of: "]]>", with: "")
        }
        return decodeEntities(value)
    }

    static func nearbyText(in html: String, around location: Int) -> String {
        let nsHTML = html as NSString
        let start = max(0, location - 1500)
        let length = min(nsHTML.length - start, 2200)
        guard length > 0 else { return "" }
        return cleanText(nsHTML.substring(with: NSRange(location: start, length: length)))
    }

    struct PositionedAnchor { var location: Int; var href: String; var innerHTML: String }

    static func positionedAnchors(in html: String) -> [PositionedAnchor] {
        guard let regex = try? NSRegularExpression(
            pattern: #"<a\b[^>]*\bhref\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+))[^>]*>(.*?)</a>"#,
            options: [.caseInsensitive, .dotMatchesLineSeparators]) else { return [] }
        let nsHTML = html as NSString
        return regex.matches(in: html, range: NSRange(location: 0, length: nsHTML.length)).compactMap { match in
            var href: String?
            for group in 1...3 where match.range(at: group).location != NSNotFound {
                href = nsHTML.substring(with: match.range(at: group)); break
            }
            guard let href else { return nil }
            let inner = match.range(at: 4).location != NSNotFound
                ? nsHTML.substring(with: match.range(at: 4)) : ""
            return PositionedAnchor(location: match.range.location, href: href, innerHTML: inner)
        }
    }

    static func positionedCaptures(_ pattern: String, in text: String) -> [(location: Int, text: String)] {
        guard let regex = try? NSRegularExpression(pattern: pattern,
                                                   options: [.caseInsensitive, .dotMatchesLineSeparators]) else { return [] }
        let nsText = text as NSString
        return regex.matches(in: text, range: NSRange(location: 0, length: nsText.length)).compactMap { match in
            guard match.numberOfRanges > 1, match.range(at: 1).location != NSNotFound else { return nil }
            return (match.range.location, nsText.substring(with: match.range(at: 1)))
        }
    }

    static func positionedTags(_ pattern: String, in text: String) -> [(location: Int, text: String)] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return [] }
        let nsText = text as NSString
        return regex.matches(in: text, range: NSRange(location: 0, length: nsText.length)).map { match in
            (match.range.location, nsText.substring(with: match.range))
        }
    }

    static func regexCaptures(_ pattern: String, in text: String) -> [[String?]] {
        guard let regex = try? NSRegularExpression(pattern: pattern,
                                                   options: [.caseInsensitive, .dotMatchesLineSeparators]) else { return [] }
        let nsText = text as NSString
        return regex.matches(in: text, range: NSRange(location: 0, length: nsText.length)).map { match in
            (1..<match.numberOfRanges).map { group in
                match.range(at: group).location == NSNotFound
                    ? nil : nsText.substring(with: match.range(at: group))
            }
        }
    }

    static func firstCapture(_ pattern: String, in text: String) -> String? {
        regexCaptures(pattern, in: text).first?.first ?? nil
    }

    static func regexReplace(_ pattern: String, in text: String, with replacement: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: pattern,
                                                   options: [.caseInsensitive, .dotMatchesLineSeparators]) else { return text }
        return regex.stringByReplacingMatches(in: text,
                                              range: NSRange(location: 0, length: (text as NSString).length),
                                              withTemplate: replacement)
    }
}

// MARK: - Built-in browser download detection (fallback path)
//
// LCWebView's WebViewDelegate currently allows every navigation, so tapping
// an .ipa link in the browser goes nowhere useful. Wire this detector into
// decidePolicyFor (navigationAction + navigationResponse): when it returns
// a URL, cancel the navigation, ask the user, then post the same
// InstallAppNotification the Sources Install button already uses.
// This never bypasses anything: the user personally navigated, logged in,
// or solved a captcha in the browser; we only catch the resulting download.

enum NekoBrowserDownloadDetector {
    /// Returns the IPA URL to offer for install, or nil to let WebKit proceed.
    static func ipaURL(navigationURL: URL?, mimeType: String? = nil,
                       contentDisposition: String? = nil) -> URL? {
        guard let navigationURL else { return nil }
        let scheme = (navigationURL.scheme ?? "").lowercased()
        if scheme == "itms-services" {
            // Handled by LCWebView's existing itmsServicesHandler; do not
            // double-handle here.
            return nil
        }
        guard scheme == "http" || scheme == "https" else { return nil }
        if NekoWebsiteSourceConverter.isIPADownloadURL(navigationURL) {
            return navigationURL
        }
        if let filename = NekoWebsiteSourceConverter.dispositionFilename(contentDisposition),
           filename.lowercased().hasSuffix(".ipa") {
            return navigationURL
        }
        // Some CDNs serve IPAs as octet-stream/zip with no filename. Only
        // treat it as an IPA when the URL also hints at a download, to
        // avoid hijacking unrelated file downloads in the browser.
        if let mimeType, ["application/octet-stream", "application/zip", "application/x-itunes-ipa"].contains(mimeType.lowercased()),
           NekoWebsiteSourceConverter.looksLikeDownloadEndpoint(navigationURL, anchorText: "") {
            return navigationURL
        }
        return nil
    }
}
