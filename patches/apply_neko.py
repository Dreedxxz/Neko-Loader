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

        // Neko Loader: offer a direct-launch Home Screen icon after a fresh
        // guest install. iOS still requires the user to allow/install the
        // shortcut profile; there is no silent pin API.
        if appToReplace == nil, signError == nil, nekoAutoAddToHomeScreen,
           !finalNewApp.isHidden {
            addToHomeScreenAppName = finalNewApp.displayName() ?? appRelativePath
            if await addToHomeScreenAlert.open() == true,
               let style = await promptForGeneratedIconStyle(),
               let profile = finalNewApp.generateWebClipConfig(withContainerId: nil, iconStyle: style),
               let data = try? PropertyListSerialization.data(fromPropertyList: profile, format: .xml, options: 0) {
                installMdm(data: data)
            }
        }
    }

    func startInstallFromUrl() async {""")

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

# --- v1.1 Liquid Glass interior design ---
# Theme + Guardian screen live in patches/NekoTheme.swift, appended to
# LCTabView.swift (already imports Foundation + SwiftUI).
tab = "LiveContainerSwiftUI/Views/LCTabView.swift"
theme = (repo / "patches/NekoTheme.swift").read_text()
tp = root / tab
tp.write_text(tp.read_text() + "\n" + theme)
print("appended Neko theme to", tab)

# Dark glass tab/nav bars + accent tint + forced dark appearance
patch(tab,
      "    let pub = NotificationCenter.default.publisher(for: UIScene.didDisconnectNotification)",
      """    let pub = NotificationCenter.default.publisher(for: UIScene.didDisconnectNotification)

    init() {
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithTransparentBackground()
        tabAppearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        tabAppearance.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.16, alpha: 0.55)
        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithTransparentBackground()
        navAppearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        navAppearance.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.16, alpha: 0.45)
        navAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
    }""")
patch(tab,
      "        .downloadAlert(helper: downloadHelper)",
      """        .preferredColorScheme(.dark)
        .tint(Color(red: 0.35, green: 0.85, blue: 1.0))
        .downloadAlert(helper: downloadHelper)""")

# My Apps: branded header, glass background, adaptive card grid
patch(app_list,
      """                LazyVStack {
                    ForEach(filteredApps, id: \\.self) { app in""",
      """                NekoMyAppsHeader(appCount: filteredApps.count)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 16)], spacing: 16) {
                    ForEach(filteredApps, id: \\.self) { app in""")
patch(app_list,
      '            .coordinateSpace(name: "scroll")',
      """            .coordinateSpace(name: "scroll")
            .nekoGlassBackground()""")

# App banner cards: glass border + softer translucent fill
banner = "LiveContainerSwiftUI/Views/AppList/LCAppBanner/LCAppBannerView.swift"
patch(banner,
      """        visualBackgroundView.backgroundColor = dynamicColors
            ? mainColor.withAlphaComponent(0.5)""",
      """        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.18).cgColor
        visualBackgroundView.backgroundColor = dynamicColors
            ? mainColor.withAlphaComponent(0.35)""")

# Sources: glass background + glass source app cards
patch(sources,
      '            .navigationTitle("lc.tabView.sources".loc)',
      """            .nekoGlassBackground()
            .navigationTitle("lc.tabView.sources".loc)""")
patch(sources,
      """        .background {
            RoundedRectangle(cornerSize: CGSize(width: 22, height: 22))
                .fill(backgroundColor)
        }""",
      """        .background {
            RoundedRectangle(cornerSize: CGSize(width: 22, height: 22))
                .fill(backgroundColor.opacity(0.7))
        }
        .overlay {
            RoundedRectangle(cornerSize: CGSize(width: 22, height: 22))
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        }""")

# Tweaks: glass background
patch("LiveContainerSwiftUI/Views/LCTweaksView.swift",
      '        .navigationTitle(isRoot ? "lc.tabView.tweaks".loc : baseUrl.lastPathComponent)',
      """        .nekoGlassBackground()
        .navigationTitle(isRoot ? "lc.tabView.tweaks".loc : baseUrl.lastPathComponent)""")

# Settings: glass background + Guardian entry at the top of the form
settings = "LiveContainerSwiftUI/Views/Settings/LCSettingsView.swift"
patch(settings,
      """        NavigationView {
            Form {""",
      """        NavigationView {
            Form {
                Section {
                    NavigationLink {
                        NekoGuardianView()
                    } label: {
                        Label("Auto-Refresh Guardian", systemImage: "shield.lefthalf.filled")
                    }
                } header: {
                    Text("Neko Loader")
                } footer: {
                    Text("Daily auto-refresh, Home Screen icons and refresh status.")
                }""")
patch(settings,
      '            .navigationBarTitle("lc.tabView.settings".loc)',
      """            .nekoGlassBackground()
            .navigationBarTitle("lc.tabView.settings".loc)""")

# --- v1.2 full redesign: custom Neko shell replaces upstream tab layout ---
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
            case .tweaks:
                LCTweaksView()
            case .settings:
                LCSettingsView()
            }
        }""")

# Sources: preview catalog header + category chips above the source list
patch(sources,
      """                    ScrollView {
                        LazyVStack(spacing: 16) {""",
      """                    ScrollView {
                        LazyVStack(spacing: 16) {
                            NekoSourcesHeader(query: $searchContext.query)
                                .padding(.horizontal)""")

print("Neko Loader patches applied.")
