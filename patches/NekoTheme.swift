// MARK: - Neko Loader own UI (v1.3)
// Primary screens are Neko Loader's own SwiftUI views. LiveContainer /
// SideStore remain the backend engine only (guest install/launch,
// refresh, sources conversion, Home Screen shortcuts, data).
// Performance on iPad 9th gen (A13): static gradient background with
// NO live blur, no materials, lazy grids, and all tab screens kept
// alive in the shell so switching is instant.

enum NekoTheme {
    static let accent = Color(red: 0.35, green: 0.85, blue: 1.0)
    static let violet = Color(red: 0.62, green: 0.45, blue: 1.0)
    static let pink = Color(red: 1.0, green: 0.45, blue: 0.85)
    static let cardStroke = Color.white.opacity(0.18)
    static let cardFill = Color.white.opacity(0.08)
    static let panelFill = Color(red: 0.07, green: 0.08, blue: 0.20)
    static let gradient = LinearGradient(
        colors: [accent, violet, pink], startPoint: .leading, endPoint: .trailing)
}

extension Notification.Name {
    static let nekoInstallIPA = Notification.Name("NekoInstallIPA")
    static let nekoInstallFromURL = Notification.Name("NekoInstallFromURL")
}

/// Static background: pre-rendered-looking gradient, zero blur cost.
struct NekoGlassBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(red: 0.10, green: 0.07, blue: 0.28),
                Color(red: 0.03, green: 0.05, blue: 0.16),
                Color(red: 0.05, green: 0.12, blue: 0.24)
            ],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

struct NekoGlassCard: ViewModifier {
    var cornerRadius: CGFloat = 22
    func body(content: Content) -> some View {
        content
            .background(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(NekoTheme.cardFill))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(NekoTheme.cardStroke, lineWidth: 1))
    }
}

extension View {
    func nekoGlassCard(cornerRadius: CGFloat = 22) -> some View {
        modifier(NekoGlassCard(cornerRadius: cornerRadius))
    }
    @ViewBuilder
    func nekoGlassBackground() -> some View {
        if #available(iOS 16.0, *) {
            self.scrollContentBackground(.hidden).background(NekoGlassBackground())
        } else {
            self.background(NekoGlassBackground())
        }
    }
}

struct NekoPawLogo: View {
    var size: CGFloat = 52
    var body: some View {
        Image(systemName: "pawprint.fill")
            .font(.system(size: size * 0.5, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
                .fill(LinearGradient(colors: [NekoTheme.violet, NekoTheme.pink, NekoTheme.accent],
                                     startPoint: .topLeading, endPoint: .bottomTrailing)))
            .overlay(RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
                .stroke(Color.white.opacity(0.35), lineWidth: 1))
    }
}

struct NekoSearchField: View {
    @Binding var query: String
    var placeholder: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(.white.opacity(0.6))
            TextField(placeholder, text: $query)
                .foregroundStyle(.white)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.white.opacity(0.6))
                }.buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 11)
        .background(Capsule().fill(Color.white.opacity(0.10)))
        .overlay(Capsule().stroke(NekoTheme.cardStroke, lineWidth: 1))
    }
}

struct NekoGradientButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 18).padding(.vertical, 11)
                .background(Capsule().fill(NekoTheme.gradient))
        }.buttonStyle(.plain)
    }
}

// MARK: - My Apps own screen pieces

struct NekoMyAppsHeader: View {
    let appCount: Int
    @Binding var query: String
    let onInstall: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                NekoPawLogo(size: 54)
                VStack(alignment: .leading, spacing: 2) {
                    Text("My Apps").font(.title.bold()).foregroundStyle(.white)
                    Text(appCount == 1 ? "1 app installed" : "\(appCount) apps installed")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                }
                Spacer()
                Label("Refresh in 7 days", systemImage: "clock.arrow.circlepath")
                    .font(.footnote.weight(.semibold)).foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(Capsule().fill(Color.white.opacity(0.12)))
                    .overlay(Capsule().stroke(NekoTheme.cardStroke, lineWidth: 1))
                NekoGradientButton(title: "Install IPA", icon: "plus", action: onInstall)
            }
            NekoSearchField(query: $query, placeholder: "Search apps")
        }
        .padding(18).nekoGlassCard()
    }
}

/// Preview-style app card: big icon, name, version, Open button.
struct NekoAppCard: View {
    @ObservedObject var app: LCAppModel
    let onOpen: () -> Void
    @AppStorage("darkModeIcon", store: LCUtils.appGroupUserDefault) private var darkModeIcon = false
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                IconImageView(icon: app.appInfo.iconIsDarkIcon(darkModeIcon))
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                Spacer()
                if app.isAppRunning {
                    Label("Running", systemImage: "play.circle.fill")
                        .font(.caption.weight(.semibold)).foregroundStyle(.green)
                }
                Menu {
                    NavigationLink {
                        LCAppSettingsView(model: app)
                    } label: { Label("App Settings", systemImage: "gearshape") }
                    Button {
                        onOpen()
                    } label: { Label("Open", systemImage: "play.fill") }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3).foregroundStyle(.white.opacity(0.7))
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(app.displayName)
                    .font(.headline).foregroundStyle(.white).lineLimit(1)
                Text("Version \(app.version)")
                    .font(.subheadline).foregroundStyle(.white.opacity(0.65)).lineLimit(1)
                Text(app.bundleIdentifier)
                    .font(.caption).foregroundStyle(.white.opacity(0.45)).lineLimit(1)
            }
            Button(action: onOpen) {
                Text(app.isSigningInProgress ? "Signing…" : "Open")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                    .background(Capsule().fill(NekoTheme.gradient))
            }.buttonStyle(.plain)
        }
        .padding(18).nekoGlassCard()
    }
}

// MARK: - Sources own screen pieces

struct NekoSourcesHeader: View {
    @Binding var query: String
    @Binding var category: String
    let onAddWebsite: () -> Void
    private let categories = ["All", "Games", "Apps", "Emulators", "Utilities", "Updates"]
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                NekoPawLogo(size: 54)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sources").font(.title.bold()).foregroundStyle(.white)
                    Text("Website catalogs, converted to native JSON inside Neko Loader.")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                }
                Spacer()
                Label("JSON Source Connected", systemImage: "checkmark.circle.fill")
                    .font(.footnote.weight(.semibold)).foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(Capsule().fill(Color.green.opacity(0.35)))
                    .overlay(Capsule().stroke(Color.white.opacity(0.25), lineWidth: 1))
                NekoGradientButton(title: "Add Website", icon: "plus", action: onAddWebsite)
            }
            NekoSearchField(query: $query, placeholder: "Search catalog")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(categories, id: \.self) { item in
                        let selected = category == item
                        Button { category = item } label: {
                            Text(item)
                                .font(.subheadline.weight(selected ? .semibold : .regular))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 16).padding(.vertical, 8)
                                .background(Capsule().fill(selected
                                    ? AnyShapeStyle(LinearGradient(colors: [NekoTheme.pink, NekoTheme.violet],
                                                                   startPoint: .leading, endPoint: .trailing))
                                    : AnyShapeStyle(Color.white.opacity(0.10))))
                                .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 1))
                        }.buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(18).nekoGlassCard()
    }
}

/// Preview-style catalog card with real source data.
struct NekoSourceCard: View {
    let app: AltStoreSourceApp
    let sourceName: String
    let isInstalled: Bool
    let onInstall: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 14) {
                AsyncImage(url: app.iconURL) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.12))
                        .overlay(Image(systemName: "app.fill").foregroundStyle(.white.opacity(0.6)))
                }
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(app.name).font(.headline).foregroundStyle(.white).lineLimit(1)
                    Text(app.subtitle ?? app.developerName ?? sourceName)
                        .font(.subheadline).foregroundStyle(.white.opacity(0.65)).lineLimit(2)
                    Text(detailLine)
                        .font(.caption).foregroundStyle(.white.opacity(0.5)).lineLimit(1)
                }
                Spacer()
            }
            Button(action: onInstall) {
                Text(isInstalled ? "Update" : "Install")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                    .background(Capsule().fill(isInstalled
                        ? AnyShapeStyle(Color.white.opacity(0.18))
                        : AnyShapeStyle(NekoTheme.gradient)))
            }.buttonStyle(.plain)
        }
        .padding(18).nekoGlassCard()
    }
    private var detailLine: String {
        var parts: [String] = []
        if let version = app.latestVersion?.version { parts.append("v\(version)") }
        if let size = app.latestVersion?.size {
            parts.append(ByteCountFormatter.string(fromByteCount: size, countStyle: .file))
        }
        parts.append(sourceName)
        return parts.joined(separator: " • ")
    }
}

// MARK: - Auto-Refresh Guardian own screen

struct NekoGuardianView: View {
    @AppStorage("NekoGuardianEnabled") private var guardianEnabled = true
    @AppStorage("NekoAutoAddToHomeScreen") private var autoAddToHomeScreen = true
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack(spacing: 14) {
                    NekoPawLogo(size: 64)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Auto-Refresh Guardian").font(.title.bold()).foregroundStyle(.white)
                        Text("Keep your apps signed without opening Neko Loader.")
                            .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                    }
                    Spacer()
                    Toggle("", isOn: $guardianEnabled).labelsHidden().tint(NekoTheme.accent)
                }
                .padding(18).nekoGlassCard()

                VStack(alignment: .leading, spacing: 10) {
                    Label("Daily at 3:00 AM via Shortcuts automation", systemImage: "calendar.badge.clock")
                        .font(.headline).foregroundStyle(.white)
                    Text("Set it up once: Shortcuts > Automation > Time of Day 3:00 AM > Run Immediately, then Connect LocalDevVPN, Wait 10 seconds, Refresh All Apps, Wait 60 seconds, Disconnect LocalDevVPN. Keep Wi-Fi on; free signing still expires after 7 days if refresh is missed.")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18).nekoGlassCard()

                VStack(spacing: 0) {
                    guardianRow(icon: "wifi", title: "Wi-Fi", detail: "Required for refresh")
                    Divider().background(Color.white.opacity(0.12)).padding(.leading, 66)
                    guardianRow(icon: "lock.shield.fill", title: "LocalDevVPN", detail: "Connect before refreshing")
                    Divider().background(Color.white.opacity(0.12)).padding(.leading, 66)
                    guardianRow(icon: "link", title: "Pairing file", detail: "Placed from your computer")
                    Divider().background(Color.white.opacity(0.12)).padding(.leading, 66)
                    guardianRow(icon: "clock.arrow.circlepath", title: "Expiry", detail: "7 days after each refresh")
                }
                .padding(.vertical, 6).nekoGlassCard()

                Button { LCUtils.openSideStore() } label: {
                    Label("Refresh Now", systemImage: "arrow.clockwise")
                        .font(.headline).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).padding(.vertical, 16)
                        .background(Capsule().fill(NekoTheme.gradient))
                }.buttonStyle(.plain)

                HStack {
                    Label("Add new apps to Home Screen", systemImage: "square.grid.2x2.fill")
                        .foregroundStyle(.white)
                    Spacer()
                    Toggle("", isOn: $autoAddToHomeScreen).labelsHidden().tint(NekoTheme.accent)
                }
                .padding(18).nekoGlassCard()
            }
            .padding(20)
        }
        .background(NekoGlassBackground())
    }

    private func guardianRow(icon: String, title: String, detail: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold)).foregroundStyle(NekoTheme.accent)
                .frame(width: 38, height: 38)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white.opacity(0.10)))
            VStack(alignment: .leading, spacing: 1) {
                Text(title).foregroundStyle(.white)
                Text(detail).font(.footnote).foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
        }
        .padding(.horizontal, 18).padding(.vertical, 11)
    }
}

// MARK: - Settings own screen
// Upstream settings form is renamed LCUpstreamSettingsView by the patch
// script and stays reachable as "Advanced Settings" so no function is lost.

struct LCSettingsView: View {
    @AppStorage("NekoAutoAddToHomeScreen") private var autoAddToHomeScreen = true
    @AppStorage("darkModeIcon", store: LCUtils.appGroupUserDefault) private var darkModeIcon = false
    @AppStorage("dynamicColors", store: LCUtils.appGroupUserDefault) private var dynamicColors = true
    @AppStorage("LCStrictHiding", store: LCUtils.appGroupUserDefault) private var strictHiding = false
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 14) {
                        NekoPawLogo(size: 54)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Settings").font(.title.bold()).foregroundStyle(.white)
                            Text("Neko Loader by Dreedxxz").font(.subheadline)
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        Spacer()
                    }
                    .padding(18).nekoGlassCard()

                    VStack(spacing: 0) {
                        toggleRow(icon: "house.fill", title: "Add new apps to Home Screen",
                                  detail: "Direct-launch icon after install", isOn: $autoAddToHomeScreen)
                        divider
                        toggleRow(icon: "moon.fill", title: "Dark app icons",
                                  detail: "Use dark icon variants", isOn: $darkModeIcon)
                        divider
                        toggleRow(icon: "paintpalette.fill", title: "Dynamic colors",
                                  detail: "Tint cards from app icons", isOn: $dynamicColors)
                        divider
                        toggleRow(icon: "eye.slash.fill", title: "Strict hiding",
                                  detail: "Hide locked apps completely", isOn: $strictHiding)
                    }
                    .padding(.vertical, 6).nekoGlassCard()

                    VStack(spacing: 0) {
                        navRow(icon: "internaldrive.fill", title: "Storage",
                               detail: "App and container sizes") { LCStorageManagementView() }
                        divider
                        navRow(icon: "stethoscope", title: "Health Check",
                               detail: "JIT-less diagnose and entitlements") { LCJITLessDiagnoseView() }
                        divider
                        navRow(icon: "macwindow.badge.plus", title: "Multitasking",
                               detail: "Window mode for guest apps") { LCMultitaskSettingView() }
                        divider
                        navRow(icon: "slider.horizontal.3", title: "Advanced Settings",
                               detail: "Certificates, JIT, data and all upstream options") {
                            LCUpstreamSettingsView()
                        }
                    }
                    .padding(.vertical, 6).nekoGlassCard()

                    VStack(alignment: .leading, spacing: 6) {
                        Text("About").font(.headline).foregroundStyle(.white)
                        Text("Unofficial fork of LiveContainer + SideStore, modified 2026-12-21. Licensed under AGPL-3.0. Source: github.com/Dreedxxz/Neko-Loader. Not endorsed by the LiveContainer or SideStore projects.")
                            .font(.footnote).foregroundStyle(.white.opacity(0.65))
                        Button("Open GitHub") {
                            UIApplication.shared.open(URL(string: "https://github.com/Dreedxxz/Neko-Loader")!)
                        }
                        .font(.subheadline.weight(.semibold)).foregroundStyle(NekoTheme.accent)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18).nekoGlassCard()
                }
                .padding(20)
            }
            .background(NekoGlassBackground())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var divider: some View {
        Divider().background(Color.white.opacity(0.12)).padding(.leading, 66)
    }
    private func toggleRow(icon: String, title: String, detail: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 14) {
            rowIcon(icon)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).foregroundStyle(.white)
                Text(detail).font(.footnote).foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
            Toggle("", isOn: isOn).labelsHidden().tint(NekoTheme.accent)
        }
        .padding(.horizontal, 18).padding(.vertical, 11)
    }
    private func navRow<Destination: View>(icon: String, title: String, detail: String,
                                            @ViewBuilder destination: @escaping () -> Destination) -> some View {
        NavigationLink(destination: destination()) {
            HStack(spacing: 14) {
                rowIcon(icon)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).foregroundStyle(.white)
                    Text(detail).font(.footnote).foregroundStyle(.white.opacity(0.6))
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.white.opacity(0.5))
            }
            .padding(.horizontal, 18).padding(.vertical, 11)
        }
        .buttonStyle(.plain)
    }
    private func rowIcon(_ icon: String) -> some View {
        Image(systemName: icon)
            .font(.system(size: 17, weight: .semibold)).foregroundStyle(NekoTheme.accent)
            .frame(width: 38, height: 38)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.10)))
    }
}

// MARK: - Shell: sidebar + keep-alive screens (no switch lag)

struct NekoShellView<Content: View>: View {
    @Binding var selectedTab: LCTabIdentifier
    let showSources: Bool
    let showTweaks: Bool
    @ViewBuilder let content: (LCTabIdentifier) -> Content
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var tabs: [(LCTabIdentifier, String, String)] {
        var result: [(LCTabIdentifier, String, String)] = [(.apps, "My Apps", "square.grid.2x2.fill")]
        if showSources { result.append((.sources, "Sources", "books.vertical.fill")) }
        result.append((.guardian, "Guardian", "shield.lefthalf.filled"))
        if showTweaks { result.append((.tweaks, "Tweaks", "wrench.and.screwdriver.fill")) }
        result.append((.settings, "Settings", "gearshape.fill"))
        return result
    }

    var body: some View {
        GeometryReader { geo in
            if sizeClass == .regular && geo.size.width > 700 {
                HStack(spacing: 0) {
                    sidebar.frame(width: 252)
                    screens
                }
            } else {
                VStack(spacing: 0) {
                    screens
                    bottomBar
                }
            }
        }
        .background(NekoGlassBackground())
    }

    /// All screens stay alive; switching only flips opacity, so there
    /// is no view rebuild or reload lag on A13.
    private var screens: some View {
        ZStack {
            ForEach(tabs, id: \.0) { tab in
                content(tab.0)
                    .opacity(selectedTab == tab.0 ? 1 : 0)
                    .allowsHitTesting(selectedTab == tab.0)
                    .accessibilityHidden(selectedTab != tab.0)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                NekoPawLogo(size: 52)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Neko Loader").font(.headline).foregroundStyle(.white)
                    Text("Liquid Glass").font(.caption).foregroundStyle(.white.opacity(0.6))
                }
            }
            .padding(.bottom, 16)

            ForEach(tabs, id: \.0) { tab in
                Button { selectedTab = tab.0 } label: {
                    HStack(spacing: 12) {
                        Image(systemName: tab.2)
                            .font(.system(size: 17, weight: .semibold)).frame(width: 26)
                        Text(tab.1)
                            .font(.body.weight(selectedTab == tab.0 ? .semibold : .regular))
                        Spacer()
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14).padding(.vertical, 12)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(selectedTab == tab.0
                              ? AnyShapeStyle(LinearGradient(
                                    colors: [NekoTheme.violet.opacity(0.85), NekoTheme.pink.opacity(0.65)],
                                    startPoint: .leading, endPoint: .trailing))
                              : AnyShapeStyle(Color.white.opacity(0.05))))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(selectedTab == tab.0 ? 0.35 : 0.10), lineWidth: 1))
                }.buttonStyle(.plain)
            }

            Spacer()
            Button {
                selectedTab = .apps
                NotificationCenter.default.post(name: .nekoInstallIPA, object: nil)
            } label: {
                Label("Install IPA", systemImage: "plus")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                    .background(Capsule().fill(NekoTheme.gradient))
            }.buttonStyle(.plain)
            Button { LCUtils.openSideStore() } label: {
                Label("Refresh", systemImage: "arrow.clockwise")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                    .background(Capsule().fill(Color.white.opacity(0.12)))
                    .overlay(Capsule().stroke(NekoTheme.cardStroke, lineWidth: 1))
            }.buttonStyle(.plain)
            NekoStorageFooter()
        }
        .padding(18)
        .background(NekoTheme.panelFill.opacity(0.85))
        .overlay(alignment: .trailing) {
            Rectangle().fill(Color.white.opacity(0.12)).frame(width: 1)
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 6) {
            ForEach(tabs, id: \.0) { tab in
                Button { selectedTab = tab.0 } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.2).font(.system(size: 19, weight: .semibold))
                        Text(tab.1).font(.caption2.weight(selectedTab == tab.0 ? .semibold : .regular))
                    }
                    .foregroundStyle(selectedTab == tab.0 ? .white : .white.opacity(0.6))
                    .frame(maxWidth: .infinity).padding(.vertical, 9)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(selectedTab == tab.0 ? Color.white.opacity(0.16) : Color.clear))
                }.buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(NekoTheme.panelFill)
        .overlay(alignment: .top) {
            Rectangle().fill(Color.white.opacity(0.12)).frame(height: 1)
        }
    }
}

struct NekoStorageFooter: View {
    var body: some View {
        let (used, total) = storageInfo()
        VStack(alignment: .leading, spacing: 6) {
            Text("Storage").font(.caption.weight(.semibold)).foregroundStyle(.white.opacity(0.75))
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.14))
                    Capsule().fill(NekoTheme.gradient)
                        .frame(width: total > 0 ? geo.size.width * CGFloat(used) / CGFloat(total) : 0)
                }
            }.frame(height: 6)
            Text("\(format(used)) of \(format(total))")
                .font(.caption2).foregroundStyle(.white.opacity(0.55))
        }
        .padding(14).nekoGlassCard(cornerRadius: 18)
    }
    private func storageInfo() -> (Int64, Int64) {
        guard let attrs = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()),
              let total = attrs[.systemSize] as? NSNumber,
              let free = attrs[.systemFreeSize] as? NSNumber else { return (0, 0) }
        return (total.int64Value - free.int64Value, total.int64Value)
    }
    private func format(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}
