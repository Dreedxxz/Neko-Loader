#!/usr/bin/env python3
"""Apply Neko Loader changes to a pinned LiveContainer checkout.

Run from the Neko-Loader repository root:
    python3 patches/apply_neko.py <path-to-livecontainer-checkout>
The bundle identifier is intentionally unchanged (com.kdt.livecontainer)
so Neko Loader installs as an in-place upgrade preserving guest apps/data.
"""
import pathlib
import sys

root = pathlib.Path(sys.argv[1])
repo = pathlib.Path(__file__).resolve().parent.parent


def patch(rel, old, new, required=True):
    p = root / rel
    text = p.read_text()
    if old not in text:
        if required:
            raise SystemExit(f"patch anchor not found in {rel}: {old[:80]!r}")
        print(f"skip (anchor absent): {rel}")
        return
    p.write_text(text.replace(old, new, 1))
    print(f"patched {rel}")


# --- Branding: display name only; bundle ID / executable / URL scheme stay ---
patch("LiveContainer/Info.plist",
      "<key>CFBundleDisplayName</key>\n\t<string>LiveContainer</string>",
      "<key>CFBundleDisplayName</key>\n\t<string>Neko Loader</string>")
pbx = root / "LiveContainer.xcodeproj/project.pbxproj"
t = pbx.read_text()
t = t.replace("INFOPLIST_KEY_CFBundleDisplayName = LiveContainer;",
              "INFOPLIST_KEY_CFBundleDisplayName = \"Neko Loader\";")
pbx.write_text(t)
print("patched project.pbxproj display name")

# --- Settings: About credits + guardian/health guidance (honest, no fake automation) ---
patch(
    "LiveContainerSwiftUI/Views/Settings/LCSettingsView.swift",
    """                Section {
                    HStack {
                        Image("GitHub")
                        Button("LiveContainer/LiveContainer") {""",
    """                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Neko Loader by Dreedxxz")
                            .font(.headline)
                        Text("Unofficial fork of LiveContainer + SideStore, modified 2026-12-21. Licensed under AGPL-3.0; source: github.com/Dreedxxz/Neko-Loader. Not endorsed by the LiveContainer or SideStore projects.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Auto-Refresh Guardian")
                            .font(.headline)
                        Text("Free Apple ID signing expires after 7 days. Set a daily Shortcuts automation: connect LocalDevVPN, wait a few seconds, run Refresh All Apps, then disconnect. Keep Wi-Fi on; if refresh is missed for more than 7 days, reinstall from a computer.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Health Check")
                            .font(.headline)
                        Text("Before refreshing check: Wi-Fi connected, LocalDevVPN connected, pairing file placed, Developer Mode on, and SideStore signed in. Guest apps share this app's sandbox; widgets, extensions and remote push generally do not work.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Image("GitHub")
                        Button("Dreedxxz/Neko-Loader") {
                            UIApplication.shared.open(URL(string: "https://github.com/Dreedxxz/Neko-Loader")!)
                        }
                    }
                    HStack {
                        Image("GitHub")
                        Button("LiveContainer/LiveContainer") {""",
)

# --- Home Screen: auto-prompt after a fresh guest install ---
app_list = "LiveContainerSwiftUI/Views/AppList/LCAppListView.swift"
patch(app_list,
      "    @StateObject private var generatedIconStyleSelector = AlertHelper<GeneratedIconStyle>()",
      """    @StateObject private var generatedIconStyleSelector = AlertHelper<GeneratedIconStyle>()
    @StateObject private var addToHomeScreenAlert = YesNoHelper()
    @State private var addToHomeScreenAppName = ""
    @AppStorage("NekoAutoAddToHomeScreen") private var nekoAutoAddToHomeScreen = true""")

patch(app_list,
      """        .alert("lc.appList.generatedIconStyleSelector.title".loc, isPresented:$generatedIconStyleSelector.show) {""",
      """        .alert("Add to Home Screen?", isPresented: $addToHomeScreenAlert.show) {
            Button("Add") {
                addToHomeScreenAlert.close(result: true)
            }
            Button("Not Now", role: .cancel) {
                addToHomeScreenAlert.close(result: false)
            }
        } message: {
            Text("\\(addToHomeScreenAppName) is installed. Add its icon to the Home Screen so tapping it opens the app directly? iOS will ask you to allow and install the shortcut profile in Settings.")
        }
        .alert("lc.appList.generatedIconStyleSelector.title".loc, isPresented:$generatedIconStyleSelector.show) {""")

patch(app_list,
      """            self.installprogressVisible = false
        }
    }
    
    func startInstallFromUrl() async {""",
      """            self.installprogressVisible = false
        }

        // Neko Loader v1.7.2: clear Installed/Updated success card.
        // Its Add to Home Screen button (fresh installs, toggle on)
        // replaces the old separate alert, so there is one signal,
        // not two. iOS still requires allowing/installing the
        // shortcut profile; there is no silent pin API.
        await NekoInstallFeedbackModel.shared.succeed(
            name: finalNewApp.displayName() ?? appRelativePath,
            isUpdate: appToReplace != nil,
            relativePath: appRelativePath,
            icon: finalNewApp.iconIsDarkIcon(false),
            warning: signError.map {
                "Installed, but signing reported: \($0)" },
            showHomeButton: appToReplace == nil
                && nekoAutoAddToHomeScreen && !finalNewApp.isHidden)
    }

    func startInstallFromUrl() async {""")

# --- v1.7.2 install feedback: visible progress + installed message ---
# Upstream progress is .navigationBarProgressBar, invisible under the
# own UI's hidden navigation bar. Drive the floating Liquid Glass
# install card (NekoInstallFeedbackModel) from every install path:
# file import, URL download + install, Sources install (tab switches
# to My Apps, card is shell-level so it shows on any tab anyway),
# update/replace, cancellation, and failure.
patch(app_list,
      """    func startInstallApp(_ fileUrl:URL) async {
        do {
            self.installprogressVisible = true
            try await installIpaFile(fileUrl)
            try FileManager.default.removeItem(at: fileUrl)
        } catch {
            errorInfo = error.localizedDescription
            errorShow = true
            self.installprogressVisible = false
        }
    }""",
      """    func startInstallApp(_ fileUrl:URL) async {
        do {
            self.installprogressVisible = true
            await NekoInstallFeedbackModel.shared.begin(
                name: fileUrl.deletingPathExtension().lastPathComponent)
            try await installIpaFile(fileUrl)
            try FileManager.default.removeItem(at: fileUrl)
        } catch {
            await NekoInstallFeedbackModel.shared.fail(
                message: error.localizedDescription)
            self.installprogressVisible = false
        }
    }""")
patch(app_list,
      """        self.installObserver = installProgress.observe(\\.fractionCompleted) { p, v in
            DispatchQueue.main.async {
                self.installProgressPercentage = Float(p.fractionCompleted)
            }
        }""",
      """        self.installObserver = installProgress.observe(\\.fractionCompleted) { p, v in
            DispatchQueue.main.async {
                self.installProgressPercentage = Float(p.fractionCompleted)
                Task { @MainActor in
                    NekoInstallFeedbackModel.shared.updateInstall(
                        progress: p.fractionCompleted)
                }
            }
        }
        Task { @MainActor in
            NekoInstallFeedbackModel.shared.updateInstall(progress: 0)
        }""")
patch(app_list,
      """        guard let newAppInfo = LCAppInfo(bundlePath: appFolderPath.path) else {
            throw "lc.appList.infoPlistCannotReadError".loc
        }""",
      """        guard let newAppInfo = LCAppInfo(bundlePath: appFolderPath.path) else {
            throw "lc.appList.infoPlistCannotReadError".loc
        }
        await NekoInstallFeedbackModel.shared.identify(
            name: newAppInfo.displayName() ?? appBundleName,
            icon: newAppInfo.iconIsDarkIcon(false))""")
# Cancellation paths: no stuck card.
patch(app_list,
      """                    if !(try await LCUtils.authenticateUser()) {
                        self.installprogressVisible = false
                        return
                    }
                } catch {
                    errorInfo = error.localizedDescription
                    errorShow = true
                    self.installprogressVisible = false
                    return
                }""",
      """                    if !(try await LCUtils.authenticateUser()) {
                        self.installprogressVisible = false
                        await NekoInstallFeedbackModel.shared.dismiss()
                        return
                    }
                } catch {
                    await NekoInstallFeedbackModel.shared.fail(
                        message: error.localizedDescription)
                    self.installprogressVisible = false
                    return
                }""")
patch(app_list,
      """            guard let installOptionChosen = await installReplaceAlert.open() else {
                // user cancelled
                self.installprogressVisible = false""",
      """            guard let installOptionChosen = await installReplaceAlert.open() else {
                // user cancelled
                self.installprogressVisible = false
                await NekoInstallFeedbackModel.shared.dismiss()""")
# Stranded-progress bug: this return never hid the progress bar.
patch(app_list,
      """        guard let finalNewApp else {
            errorInfo = "lc.appList.appInfoInitError".loc
            errorShow = true
            return
        }""",
      """        guard let finalNewApp else {
            self.installprogressVisible = false
            await NekoInstallFeedbackModel.shared.fail(
                message: "lc.appList.appInfoInitError".loc)
            return
        }""")
# Signing warning goes on the success card, not a second alert.
patch(app_list,
      """        if let signError {
            if signSuccess {
                errorInfo = "\\("lc.appList.signSuccessWithError".loc)\\n\\n\\(signError)"
            } else {
                errorInfo = signError.loc
            }
            errorShow = true
        }""",
      """        if let signError {
            // Shown as the warning line on the Installed card below;
            // the app is in My Apps either way (left unsigned).
            print("Neko Loader install signing warning: \(signError)")
        }""")
# URL install: begin card, download stage, failure card, cancel.
patch(app_list,
      """        self.installprogressVisible = true
        defer {
            self.installprogressVisible = false
        }""",
      """        self.installprogressVisible = true
        await NekoInstallFeedbackModel.shared.begin(
            name: installUrl.deletingPathExtension().lastPathComponent)
        defer {
            self.installprogressVisible = false
        }""")
patch(app_list,
      """            if downloadHelper.cancelled {
                return
            }""",
      """            if downloadHelper.cancelled {
                await NekoInstallFeedbackModel.shared.dismiss()
                return
            }""")
# The three installFromUrl catch blocks share text; patch each with
# surrounding context so failures land on the card, not a bare alert.
patch(app_list,
      """            do {
                try await installIpaFile(installUrl)
            } catch {
                errorInfo = error.localizedDescription
                errorShow = true
            }""",
      """            do {
                try await installIpaFile(installUrl)
            } catch {
                await NekoInstallFeedbackModel.shared.fail(
                    message: error.localizedDescription)
            }""")
patch(app_list,
      """            try await downloadHelper.download(url: installUrl, to: destinationURL)""",
      """            await NekoInstallFeedbackModel.shared.updateDownload(
                progress: 0, detail: "")
            try await downloadHelper.download(url: installUrl, to: destinationURL)""")
patch(app_list,
      """            try await installIpaFile(destinationURL)
            try fileManager.removeItem(at: destinationURL)
        } catch {
            errorInfo = error.localizedDescription
            errorShow = true
        }""",
      """            try await installIpaFile(destinationURL)
            try fileManager.removeItem(at: destinationURL)
        } catch {
            await NekoInstallFeedbackModel.shared.fail(
                message: error.localizedDescription)
        }""")


# --- v1.7: per-app menu actions (three-dot + long-press) ---
# v1.6 device report: "App Settings" inside the card Menu could not be
# tapped (SwiftUI NavigationLink inside Menu is unreliable) and there
# was no per-app Add to Home Screen. The card menu is now all Buttons
# wired to the same upstream paths LCAppBanner uses: openSettings ->
# openNavigationView(LCAppSettingsView), createAppClip ->
# promptForGeneratedIconStyle + generateWebClipConfig + installMdm,
# copyLaunchUrl -> livecontainer://livecontainer-launch pasteboard URL.
patch(app_list,
      "    func installMdm(data: Data) {",
      """    func nekoOpenAppSettings(app: LCAppModel) {
        openNavigationView(view: AnyView(LCAppSettingsView(model: app).navigationBarHidden(false)))
    }

    func nekoAddToHomeScreen(app: LCAppModel) {
        Task {
            guard let style = await promptForGeneratedIconStyle() else { return }
            do {
                guard let profile = app.appInfo.generateWebClipConfig(
                    withContainerId: app.uiSelectedContainer?.folderName,
                    iconStyle: style
                ) else {
                    throw CocoaError(.propertyListWriteInvalid)
                }
                let data = try PropertyListSerialization.data(fromPropertyList: profile, format: .xml, options: 0)
                installMdm(data: data)
            } catch {
                errorInfo = error.localizedDescription
                errorShow = true
            }
        }
    }

    func nekoOpenDataFolder(app: LCAppModel) -> Bool {
        guard let folderName = app.uiSelectedContainer?.folderName,
              let url = URL(string: "shareddocuments://\\(LCPath.dataPath.path)/\\(folderName)"),
              UIApplication.shared.canOpenURL(url) else {
            return false
        }
        UIApplication.shared.open(url)
        return true
    }

    func nekoCopyLaunchURL(app: LCAppModel) -> Bool {
        guard let relativeBundlePath = app.appInfo.relativeBundlePath else {
            return false
        }
        if let folderName = app.uiSelectedContainer?.folderName {
            UIPasteboard.general.string = "livecontainer://livecontainer-launch?bundle-name=\\(relativeBundlePath)&container-folder-name=\\(folderName)"
        } else {
            UIPasteboard.general.string = "livecontainer://livecontainer-launch?bundle-name=\\(relativeBundlePath)"
        }
        return true
    }

    func installMdm(data: Data) {""")

# Webclip organization branding (cosmetic)
patch("LiveContainerSwiftUI/Models/LCAppInfo.m",
      '@"LiveContainer"', '@"Neko Loader"', required=False)

# --- Sources: website URL -> native catalog via converter fallback ---
sources = "LiveContainerSwiftUI/Views/LCAltStoreSourcesView.swift"
patch(sources,
      """        do {
            let (source, data) = try await AltStoreSourceLoader.load(from: url)""",
      """        do {
            let (source, data): (AltStoreSource, Data)
            do {
                (source, data) = try await AltStoreSourceLoader.load(from: url)
            } catch {
                // Neko Loader: the pasted URL may be an IPA website, direct
                // .ipa link, RSS/API/sitemap or GitHub repo rather than a
                // source JSON. Convert its public catalog into a local
                // source JSON; login/captcha/paywall sites are never
                // bypassed and surface an honest error instead.
                let result = try await NekoWebsiteSourceConverter().convert(url: url)
                let decoded = try AltStoreSourceLoader.decode(from: result.sourceJSONData, baseURL: result.finalURL)
                (source, data) = (decoded, result.sourceJSONData)
            }""")

converter = (repo / "patches/NekoWebsiteSourceConverter.swift").read_text()
converter = converter.replace("import Foundation\n", "", 1)
sp = root / sources
sp.write_text(sp.read_text() + "\n\n// MARK: - Neko Loader website source converter\n" + converter)
print("appended website converter to", sources)

# --- Built-in browser: detect tapped .ipa downloads and offer install ---
web = "LiveContainerSwiftUI/Views/AppList/LCWebView.swift"
patch(web,
      """        if url.scheme == "itms-services", let handler = itmsServicesHandler {""",
      """        if url.pathExtension.lowercased() == "ipa" {
            installAppAlertMsg = "Install \\(url.lastPathComponent) as a guest app in Neko Loader?"
            if let doInstall = await installAppAlert.open(), !doInstall {
                return
            }
            isPresent = false
            NotificationCenter.default.post(name: NSNotification.InstallAppNotification, object: ["url": url])
            return
        }

        if url.scheme == "itms-services", let handler = itmsServicesHandler {""")
patch(web,
      """        if(scheme == "http" || scheme == "about" || scheme == "itms-apps") {
            return;
        }""",
      """        if((scheme == "http" || scheme == "https") && url.pathExtension.lowercased() == "ipa") {
            Task{ await urlSchemeHandler(url) }
            return
        }
        if(scheme == "http" || scheme == "about" || scheme == "itms-apps") {
            return;
        }""")

# --- v1.3 own UI: Neko screens, upstream engine only ---
# Theme/screens live in patches/NekoTheme.swift, appended to
# LCTabView.swift (already imports Foundation + SwiftUI).
tab = "LiveContainerSwiftUI/Views/LCTabView.swift"
theme = (repo / "patches/NekoTheme.swift").read_text()
tp = root / tab
tp.write_text(tp.read_text() + "\n" + theme)
print("appended Neko own UI to", tab)

# --- v1.7 direct-launch cover: begin cover in dispatchURL (earliest
# SwiftUI point, before deepLink renders My Apps), finish when the
# launch attempt returns (success: guest takes over; failure: cover
# dismisses and the existing error alert shows). ---
patch(tab,
      "        sharedModel.deepLink = url",
      """        if url.host?.lowercased() == "livecontainer-launch" {
            Task { @MainActor in NekoDirectLaunchModel.shared.begin(url: url) }
        }
        sharedModel.deepLink = url""")
patch(app_list,
      "    func launchAppWithBundleId(bundleId : String, container : String?, urlStr: String? = nil, forceJIT: Bool? = nil) async {",
      """    func launchAppWithBundleId(bundleId : String, container : String?, urlStr: String? = nil, forceJIT: Bool? = nil) async {
        defer { Task { @MainActor in NekoDirectLaunchModel.shared.finish() } }""")

# Guardian tab identifier
patch("LiveContainerSwiftUI/Utilities/Shared.swift",
      "    case settings\n}",
      "    case settings\n    case guardian\n}")

# Forced dark + accent; no blur nav/tab appearance (A13 performance)
patch(tab,
      "        .downloadAlert(helper: downloadHelper)",
      """        .preferredColorScheme(.light)
        .tint(Color(red: 0.35, green: 0.85, blue: 1.0))
        // v1.7.2: stock download alert replaced by the Liquid Glass
        // install card in the shell (with its own Cancel button).""")

# Shell replaces upstream TabView; screens kept alive inside shell
patch(tab,
      """        TabView(selection: $sharedModel.selectedTab) {
            if DataManager.shared.model.multiLCStatus != 2 {
                LCSourcesView()
                    .tabItem {
                        Label("lc.tabView.sources".loc, systemImage: "books.vertical")
                    }
                    .tag(LCTabIdentifier.sources)
            }
            LCAppListView()
                .tabItem {
                    Label("lc.tabView.apps".loc, systemImage: "square.stack.3d.up.fill")
                }
                .tag(LCTabIdentifier.apps)
            if DataManager.shared.model.multiLCStatus != 2 {
                LCTweaksView()
                    .tabItem{
                        Label("lc.tabView.tweaks".loc, systemImage: "wrench.and.screwdriver")
                    }
                    .tag(LCTabIdentifier.tweaks)
            }
            
            LCSettingsView()
                .tabItem {
                    Label("lc.tabView.settings".loc, systemImage: "gearshape.fill")
                }
                .tag(LCTabIdentifier.settings)
        }""",
      """        NekoShellView(
            selectedTab: $sharedModel.selectedTab,
            showSources: DataManager.shared.model.multiLCStatus != 2,
            showTweaks: DataManager.shared.model.multiLCStatus != 2
        ) { tab in
            switch tab {
            case .sources:
                LCSourcesView()
            case .apps:
                LCAppListView()
            case .guardian:
                NekoGuardianView()
            case .tweaks:
                NekoTweaksView()
            case .settings:
                LCSettingsView()
            }
        }""")

import re

def regex_patch(rel, pattern, repl, flags=re.DOTALL):
    p = root / rel
    text = p.read_text()
    new_text, n = re.subn(pattern, repl, text, count=1, flags=flags)
    if n == 0:
        raise SystemExit(f"regex anchor not found in {rel}: {pattern[:80]!r}")
    p.write_text(new_text)
    print(f"regex-patched {rel}")

# --- My Apps: own grid screen, NO top toolbar (+ / SideStore logo gone) ---
# Replace the upstream ScrollView list with the preview card grid while
# keeping every alert/importer/notification modifier below it intact.
regex_patch(app_list,
    r"            ScrollView \{.*?            \}\n            \.navigationBarProgressBar",
    """            ScrollView {
                NavigationLink(
                    destination: navigateTo,
                    isActive: $isNavigationActive,
                    label: { EmptyView() })
                .hidden()
                VStack(spacing: 16) {
                    NekoMyAppsHeader(appCount: filteredApps.count, query: $searchContext.query) {
                        choosingIPA = true
                    }
                    if filteredApps.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "square.grid.2x2")
                                .font(.system(size: 44)).foregroundStyle(NekoTheme.ink.opacity(0.45))
                            Text(searchContext.query.isEmpty
                                 ? "No apps yet. Tap Install IPA to add one."
                                 : "No apps match your search.")
                                .foregroundStyle(NekoTheme.ink.opacity(0.65))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 60)
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 16)], spacing: 16) {
                            ForEach(filteredApps, id: \\.self) { app in
                                NekoAppCard(app: app, onOpen: {
                                    Task {
                                        do { try await app.runApp() }
                                        catch {
                                            errorInfo = error.localizedDescription
                                            errorShow = true
                                        }
                                    }
                                }, onUninstall: { removeApp(app: app) }, onOpenSettings: { nekoOpenAppSettings(app: app) }, onAddToHomeScreen: { nekoAddToHomeScreen(app: app) }, onCopyLaunchURL: { nekoCopyLaunchURL(app: app) }, onOpenMultitask: { Task { do { try await app.runApp(multitask: true) } catch { errorInfo = error.localizedDescription; errorShow = true } } }, onOpenDataFolder: { nekoOpenDataFolder(app: app) })
                            }
                        }
                    }
                    if !sharedModel.isHiddenAppUnlocked && !sharedModel.hiddenApps.isEmpty
                        && !LCUtils.appGroupUserDefault.bool(forKey: "LCStrictHiding") {
                        Button {
                            Task { await authenticateUser() }
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: "lock.fill")
                                    .font(.title2).foregroundStyle(NekoTheme.violet)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Hidden Apps").font(NekoTheme.dot(20))
                                        .foregroundStyle(NekoTheme.ink)
                                    Text("Tap to unlock with Face ID / passcode")
                                        .font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.65))
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(NekoTheme.ink.opacity(0.45))
                            }
                            .padding(18).nekoGlassCard(cornerRadius: 20)
                            .contentShape(Rectangle())
                        }.buttonStyle(.plain)
                    }
                    if sharedModel.isHiddenAppUnlocked && !filteredHiddenApps.isEmpty {
                        HStack {
                            Text("Hidden Apps").font(.title3.bold()).foregroundStyle(NekoTheme.ink)
                            Spacer()
                        }
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 16)], spacing: 16) {
                            ForEach(filteredHiddenApps, id: \\.self) { app in
                                NekoAppCard(app: app, onOpen: {
                                    Task {
                                        do { try await app.runApp() }
                                        catch {
                                            errorInfo = error.localizedDescription
                                            errorShow = true
                                        }
                                    }
                                }, onUninstall: { removeApp(app: app) }, onOpenSettings: { nekoOpenAppSettings(app: app) }, onAddToHomeScreen: { nekoAddToHomeScreen(app: app) }, onCopyLaunchURL: { nekoCopyLaunchURL(app: app) }, onOpenMultitask: { Task { do { try await app.runApp(multitask: true) } catch { errorInfo = error.localizedDescription; errorShow = true } } }, onOpenDataFolder: { nekoOpenDataFolder(app: app) })
                            }
                        }
                    }
                    Text(filteredApps.count == 1 ? "1 app" : "\\(filteredApps.count) apps")
                        .font(.footnote).foregroundStyle(NekoTheme.ink.opacity(0.55))
                        .onTapGesture(count: 3) {
                            Task { await authenticateUser() }
                        }
                }
                .padding(20)
            }
            .background(NekoGlassBackground())
            .navigationBarProgressBar""")

# Remove upstream toolbar (+, SideStore logo, link, sort) and title
regex_patch(app_list,
    r"            \.navigationTitle\(\"lc\.appList\.myApps\"\.loc\)\n            \.toolbar \{.*?\n            \}\n        \}",
    """            .navigationBarHidden(true)
        }""")

# Sidebar Install IPA button reaches the file importer
patch(app_list,
      "        .betterFileImporter(isPresented: $choosingIPA",
      """        .onReceive(NotificationCenter.default.publisher(for: .nekoInstallIPA)) { _ in
            choosingIPA = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .nekoOpenInstalledApp)) { note in
            guard let path = note.userInfo?["relativePath"] as? String,
                  let app = (sharedModel.apps + sharedModel.hiddenApps)
                    .first(where: { $0.appInfo.relativeBundlePath == path })
            else { return }
            Task {
                do { try await app.runApp() }
                catch {
                    errorInfo = error.localizedDescription
                    errorShow = true
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .nekoAddInstalledToHomeScreen)) { note in
            guard let path = note.userInfo?["relativePath"] as? String,
                  let app = (sharedModel.apps + sharedModel.hiddenApps)
                    .first(where: { $0.appInfo.relativeBundlePath == path })
            else { return }
            nekoAddToHomeScreen(app: app)
        }
        .onReceive(NotificationCenter.default.publisher(for: .nekoCancelInstallDownload)) { _ in
            downloadHelper.cancel()
            Task { @MainActor in NekoInstallFeedbackModel.shared.dismiss() }
        }
        .onChange(of: downloadHelper.downloadProgress) { value in
            guard downloadHelper.isDownloading else { return }
            let fmt = ByteCountFormatter()
            fmt.allowedUnits = [.useKB, .useMB, .useGB]
            fmt.countStyle = .file
            let detail = downloadHelper.totalSize > 0
                ? "\(fmt.string(fromByteCount: downloadHelper.downloadedSize)) / \(fmt.string(fromByteCount: downloadHelper.totalSize))"
                : fmt.string(fromByteCount: downloadHelper.downloadedSize)
            Task { @MainActor in
                NekoInstallFeedbackModel.shared.updateDownload(
                    progress: Double(value), detail: detail)
            }
        }
        .betterFileImporter(isPresented: $choosingIPA""")

# --- Sources: own catalog screen, NO top toolbar ---
patch(sources,
      "    @State private var isManagingSources = false",
      """    @State private var isManagingSources = false
    @State private var nekoCategory = "All"
    @State private var showWebsiteToJSON = false
    @State private var nekoSelectedSourceURL: URL?
    @State private var nekoShowSourceURLCopied = false""")
regex_patch(sources,
    r"            Group \{.*?            \}\n            \.navigationTitle\(\"lc\.tabView\.sources\"\.loc\)\n            \.toolbar \{.*?\n            \}\n        \}",
    """            ScrollView {
                VStack(spacing: 16) {
                    if let selected = nekoSelectedSource {
                        // Per-source page: ONLY this source's apps.
                        HStack(spacing: 12) {
                            Button {
                                nekoSelectedSourceURL = nil
                                searchContext.query = ""
                                nekoCategory = "All"
                            } label: {
                                Label("Sources", systemImage: "chevron.left")
                                    .font(.subheadline.weight(.semibold)).foregroundStyle(NekoTheme.ink)
                                    .padding(.horizontal, 14).padding(.vertical, 10)
                                    .background(Capsule().fill(Color.white.opacity(0.55)))
                                    .overlay(Capsule().stroke(NekoTheme.cardStroke, lineWidth: 1))
                            }.buttonStyle(.plain)
                            Spacer()
                            Button {
                                Task { await viewModel.refreshSource(selected) }
                            } label: {
                                Label("Refresh", systemImage: "arrow.clockwise")
                                    .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                                    .padding(.horizontal, 16).padding(.vertical, 10)
                                    .background(Capsule().fill(NekoTheme.gradient))
                            }.buttonStyle(.plain)
                        }
                        HStack(spacing: 16) {
                            NekoRemoteIcon(url: selected.primaryIconURL)
                                .frame(width: 72, height: 72)
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(selected.displayName).font(NekoTheme.dot(28))
                                    .foregroundStyle(NekoTheme.ink).lineLimit(2)
                                Text(selected.url.host ?? selected.url.absoluteString)
                                    .font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.6)).lineLimit(1)
                                Text(nekoSourceStatus(selected))
                                    .font(.footnote.weight(.semibold)).foregroundStyle(NekoTheme.violet)
                            }
                            Spacer()
                        }
                        NekoSearchField(query: $searchContext.query, placeholder: "Search in \(selected.displayName)")
                        NekoCategoryChips(category: $nekoCategory)
                        if selected.isLoading && selected.source == nil {
                            VStack(spacing: 12) {
                                ProgressView()
                                Text("Loading this source…").foregroundStyle(NekoTheme.ink.opacity(0.65))
                            }.frame(maxWidth: .infinity).padding(.vertical, 50)
                        } else if let sourceError = selected.error, selected.source == nil {
                            VStack(spacing: 12) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.system(size: 44)).foregroundStyle(.orange)
                                Text(sourceError).foregroundStyle(NekoTheme.ink.opacity(0.75))
                                    .multilineTextAlignment(.center)
                                NekoGradientButton(title: "Retry", icon: "arrow.clockwise") {
                                    Task { await viewModel.refreshSource(selected) }
                                }
                            }.frame(maxWidth: .infinity).padding(.vertical, 40)
                        } else if nekoApps(for: selected).isEmpty {
                            Text(searchContext.query.isEmpty && nekoCategory == "All"
                                 ? "This source has no apps yet. Tap Refresh to reload it."
                                 : "No apps in this source match your search.")
                                .foregroundStyle(NekoTheme.ink.opacity(0.65))
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity).padding(.vertical, 50)
                        } else {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 16)], spacing: 16) {
                                ForEach(nekoApps(for: selected), id: \\.id) { app in
                                    NekoSourceCard(
                                        app: app,
                                        sourceName: selected.displayName,
                                        isInstalled: sharedModel.apps.contains {
                                            $0.bundleIdentifier == app.bundleIdentifier
                                        }
                                    ) { install(app: app) }
                                }
                            }
                        }
                    } else {
                        // Sources home: one card per source, no mixed grid.
                        NekoSourcesHeader(query: $searchContext.query, category: $nekoCategory,
                                          showCategories: false) {
                            isManagingSources = true
                        }
                        NekoWebsiteToJSONCard { showWebsiteToJSON = true }
                        if viewModel.sources.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "link.badge.plus")
                                    .font(.system(size: 48)).foregroundStyle(NekoTheme.ink.opacity(0.45))
                                Text("No sources yet. Tap Convert Website above and paste an IPA website (a bare domain like iosgods.com works) or a source URL; each converted site becomes its own source card here. Manage Sources adds/removes source URLs directly.")
                                    .foregroundStyle(NekoTheme.ink.opacity(0.65))
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity).padding(.vertical, 50)
                        } else if nekoFilteredSources.isEmpty {
                            Text("No sources match your search.")
                                .foregroundStyle(NekoTheme.ink.opacity(0.65))
                                .frame(maxWidth: .infinity).padding(.vertical, 50)
                        } else {
                            ForEach(nekoFilteredSources, id: \\.id) { item in
                                NekoSourceListCard(
                                    name: item.displayName,
                                    subtitle: item.url.host ?? item.url.absoluteString,
                                    iconURL: item.primaryIconURL,
                                    statusText: nekoSourceStatus(item),
                                    isError: item.error != nil && item.source == nil,
                                    isLoading: item.isLoading,
                                    onOpen: {
                                        searchContext.query = ""
                                        nekoCategory = "All"
                                        nekoSelectedSourceURL = item.url
                                    },
                                    onRefresh: { Task { await viewModel.refreshSource(item) } },
                                    onCopyURL: {
                                        UIPasteboard.general.string = item.url.absoluteString
                                        nekoShowSourceURLCopied = true
                                    },
                                    onRemove: { sourcePendingRemoval = item }
                                )
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(NekoGlassBackground())
            .navigationBarHidden(true)
            .alert("Source URL copied", isPresented: $nekoShowSourceURLCopied) {
                Button("OK", role: .cancel) {}
            }
            .sheet(isPresented: $showWebsiteToJSON) {
                NekoWebsiteToJSONSheet { rawValue in
                    await nekoConvertWebsite(rawValue)
                }
            }
        }""")
# Per-source pages (v1.7): Sources home lists source cards only;
# tapping one shows ONLY that source's apps. No mixed all-sources grid.
patch(sources,
      "    private var isFiltering: Bool {",
      """    private var nekoSelectedSource: AltStoreSourcesViewModel.SourceItem? {
        guard let nekoSelectedSourceURL else { return nil }
        return viewModel.sources.first(where: { $0.url == nekoSelectedSourceURL })
    }

    private var nekoFilteredSources: [AltStoreSourcesViewModel.SourceItem] {
        let query = searchContext.query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return viewModel.sources }
        return viewModel.sources.filter {
            $0.displayName.localizedCaseInsensitiveContains(query)
                || $0.url.absoluteString.localizedCaseInsensitiveContains(query)
        }
    }

    private func nekoSourceStatus(_ item: AltStoreSourcesViewModel.SourceItem) -> String {
        if item.isLoading && item.source == nil { return "Loading…" }
        if let error = item.error, item.source == nil { return error }
        let count = item.source?.apps.count ?? 0
        return count == 1 ? "1 app" : "\\(count) apps"
    }

    private func nekoApps(for item: AltStoreSourcesViewModel.SourceItem) -> [AltStoreSourceApp] {
        filteredApps(for: item).filter { app in
            guard nekoCategory != "All" else { return true }
            let haystack = [app.name, app.subtitle ?? "", app.description ?? "",
                            app.developerName ?? ""].joined(separator: " ").lowercased()
            let keywords: [String: [String]] = [
                "Games": ["game", "rpg", "racing", "shooter", "puzzle"],
                "Apps": ["app", "tool", "player", "browser", "chat"],
                "Emulators": ["emulator", "retro", "console"],
                "Utilities": ["utility", "tool", "manager", "cleaner"],
                "Updates": ["update", "new", "latest"]
            ]
            return (keywords[nekoCategory] ?? []).contains(where: { haystack.contains($0) })
        }
    }

    private var isFiltering: Bool {""")
# Website-to-JSON conversion: validate with the converter first so an
# account-gated/empty site shows an honest message in the sheet and is
# NOT added as a broken source; only then reuse addSource persistence.
patch(sources,
      "    @MainActor\n    private func handleAddSource(_ rawValue: String) async -> Bool {",
      """    @MainActor
    private func nekoConvertWebsite(_ rawValue: String) async -> String? {
        let url: URL
        do {
            url = try NekoWebsiteSourceConverter.normalizeInput(rawValue)
        } catch {
            return error.localizedDescription
        }
        do {
            let result = try await NekoWebsiteSourceConverter().convert(url: url)
            guard result.appCount > 0 else {
                return "This site keeps its downloads behind an account, so no installable repo JSON could be built from its public pages."
            }
        } catch {
            return error.localizedDescription
        }
        if let error = await viewModel.addSource(from: url.absoluteString) {
            return error
        }
        if let item = viewModel.sources.first(where: { $0.url == url }),
           let itemError = item.error {
            return itemError
        }
        return nil
    }

    @MainActor
    private func handleAddSource(_ rawValue: String) async -> Bool {""")

# Manage Sources sheet: website conversion mentioned, placeholder fixed
patch(sources,
      '                        TextField("https://example.com/source.json", text: $manualSourceValue)',
      """                        Text("Paste an IPA website (a bare domain works), a direct .ipa link, a GitHub repo, or an AltStore/SideStore source URL. Websites are converted into a native catalog; account/captcha/paywall sites are never bypassed.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        TextField("https://example.com", text: $manualSourceValue)""")
patch(sources,
      '            .navigationTitle("lc.sources.addSource".loc)',
      '            .navigationTitle("Manage Sources")')

# Drop upstream searchable bar (own search field is in the header)
patch(sources,
      "        .searchable(text: $searchContext.query, placement: .navigationBarDrawer(displayMode: .always))\n",
      "")

# --- Settings: rename upstream form; own screen is LCSettingsView ---
settings = "LiveContainerSwiftUI/Views/Settings/LCSettingsView.swift"
patch(settings,
      "struct LCSettingsView: View {",
      "struct LCUpstreamSettingsView: View {")
patch(settings,
      '            .navigationBarTitle("lc.tabView.settings".loc)',
      """            .nekoGlassBackground()
            .navigationBarTitle("Advanced Settings")""")

# Tweaks: glass background (upstream screen, reachable from sidebar)
patch("LiveContainerSwiftUI/Views/LCTweaksView.swift",
      '        .navigationTitle(isRoot ? "lc.tabView.tweaks".loc : baseUrl.lastPathComponent)',
      """        .nekoGlassBackground()
        .navigationTitle(isRoot ? "Tweaks" : baseUrl.lastPathComponent)""")


# --- v1.4: real Neko logo asset + in-app refresh intent ---
import base64 as _b64
import json as _json
_logo_dir = root / "Resources/Assets.xcassets/NekoLogo.imageset"
_logo_dir.mkdir(parents=True, exist_ok=True)
(_logo_dir / "NekoLogo.png").write_bytes(
    _b64.b64decode((repo / "assets-b64/icon.png.b64").read_text()))
(_logo_dir / "Contents.json").write_text(_json.dumps({
    "images": [{"filename": "NekoLogo.png", "idiom": "universal", "scale": "1x"}],
    "info": {"author": "xcode", "version": 1}}, indent=2))
print("added NekoLogo image asset")

# Import the embedded SideStoreSupport framework so Refresh can run
# in-app via RefreshAllAppsIntent instead of opening SideStore UI.
patch(tab, "import SwiftUI", "import SwiftUI\nimport SideStoreSupport\nimport Network\nimport BackgroundTasks\nimport UserNotifications")

# Link SideStoreSupport into the LiveContainerSwiftUI target
# (it was embedded only). Add a Frameworks build file + phase entry.
_pbx = root / "LiveContainer.xcodeproj/project.pbxproj"
_pt = _pbx.read_text()
_build_id = "4E454B4F4C4F414445523134"
if _build_id not in _pt:
    _pt = _pt.replace(
        "173545AF2E2C7913001B3B4C /* SideStoreSupport.framework in Embed Frameworks */ = {isa = PBXBuildFile; fileRef = 173545A82E2C7913001B3B4C /* SideStoreSupport.framework */; settings = {ATTRIBUTES = (CodeSignOnCopy, RemoveHeadersOnCopy, ); }; };",
        "173545AF2E2C7913001B3B4C /* SideStoreSupport.framework in Embed Frameworks */ = {isa = PBXBuildFile; fileRef = 173545A82E2C7913001B3B4C /* SideStoreSupport.framework */; settings = {ATTRIBUTES = (CodeSignOnCopy, RemoveHeadersOnCopy, ); }; };\n\t\t"
        + _build_id + " /* SideStoreSupport.framework in Frameworks */ = {isa = PBXBuildFile; fileRef = 173545A82E2C7913001B3B4C /* SideStoreSupport.framework */; };",
        1)
    _pt = _pt.replace(
        "\t\t\t\t174140D62D9C176F00F3F928 /* libarchive.tbd in Frameworks */,",
        "\t\t\t\t174140D62D9C176F00F3F928 /* libarchive.tbd in Frameworks */,\n\t\t\t\t"
        + _build_id + " /* SideStoreSupport.framework in Frameworks */,",
        1)
    _pbx.write_text(_pt)
    print("linked SideStoreSupport into LiveContainerSwiftUI")

# --- v1.5: Doto dot-matrix font (SIL OFL 1.1; see patches/DOTO-OFL.txt) ---
# Real Nothing NDot has no open license; Doto is the open alternative.
_font_path = root / "Resources/Doto.ttf"
_font_path.write_bytes(_b64.b64decode((repo / "assets-b64/Doto.ttf.b64").read_text()))
patch("LiveContainer/Info.plist",
      "<key>CFBundleDisplayName</key>",
      "<key>UIAppFonts</key>\n\t<array>\n\t\t<string>Doto.ttf</string>\n\t</array>\n\t<key>CFBundleDisplayName</key>")
# Explicit resource entry: synchronized-group membership does not copy
# unknown .ttf types into the app bundle (verified in v1.5.0 build 1).
_pbx2 = root / "LiveContainer.xcodeproj/project.pbxproj"
_pt2 = _pbx2.read_text()
_font_build = "4E454B4F444F544F465F4E54"
_font_ref = "4E454B4F444F544F52454631"
if _font_build not in _pt2:
    _pt2 = _pt2.replace(
        "/* End PBXBuildFile section */",
        "\t\t" + _font_build + " /* Doto.ttf in Resources */ = {isa = PBXBuildFile; fileRef = " + _font_ref + " /* Doto.ttf */; };\n/* End PBXBuildFile section */", 1)
    _pt2 = _pt2.replace(
        "/* End PBXFileReference section */",
        "\t\t" + _font_ref + " /* Doto.ttf */ = {isa = PBXFileReference; lastKnownFileType = file; path = Resources/Doto.ttf; sourceTree = \"<group>\"; };\n/* End PBXFileReference section */", 1)
    _pt2 = _pt2.replace(
        "17DCE99B2C7067EC00731D42 /* Resources */ = {\n\t		isa = PBXResourcesBuildPhase;\n\t		buildActionMask = 2147483647;\n\t		files = (",
        "17DCE99B2C7067EC00731D42 /* Resources */ = {\n\t		isa = PBXResourcesBuildPhase;\n\t		buildActionMask = 2147483647;\n\t		files = (\n\t			" + _font_build + " /* Doto.ttf in Resources */,",
        1)
    _pbx2.write_text(_pt2)
    print("added Doto.ttf resource entry")
patch("LiveContainer/Info.plist",
      "<string>com.kdt.livecontainer.bgtask.*</string>",
      "<string>com.kdt.livecontainer.bgtask.*</string>\n\t\t<string>com.kdt.livecontainer.neko-refresh</string>")
print("added Doto font")

print("Neko Loader patches applied.")
