// MARK: - Neko Loader own UI (v1.7, preview-matched)
// Layout follows the approved preview screen by screen: light
// iridescent glass background with cyan/violet/pink glow, narrow
// glass sidebar with the real Neko Loader logo, centered app cards.
// Performance on iPad 9th gen (A13): static pre-rendered-style
// gradients (no live blur/materials), lazy grids, screens mounted
// lazily once and kept alive, lightweight own Tweaks/Settings.

enum NekoTheme {
    static let ink = Color(red: 0.13, green: 0.14, blue: 0.38)
    static let accent = Color(red: 0.25, green: 0.65, blue: 1.0)
    static let violet = Color(red: 0.62, green: 0.45, blue: 1.0)
    static let pink = Color(red: 1.0, green: 0.50, blue: 0.85)
    static let cardStroke = Color.white.opacity(0.65)
    static let cardFill = Color.white.opacity(0.55)
    static let gradient = LinearGradient(
        colors: [pink, violet, accent], startPoint: .leading, endPoint: .trailing)
    /// Nothing-style dot-matrix display font. The real NDot has no
    /// open license, so v1.5 embeds Doto Bold (SIL OFL 1.1, license
    /// in repo patches/DOTO-OFL.txt) instanced from the variable
    /// font. Display text only; body stays system for readability.
    static func dot(_ size: CGFloat) -> Font { .custom("Doto-Black", size: size) }
}

extension Notification.Name {
    static let nekoInstallIPA = Notification.Name("NekoInstallIPA")
    static let nekoInstallFromURL = Notification.Name("NekoInstallFromURL")
    static let nekoOpenInstalledApp = Notification.Name("NekoOpenInstalledApp")
    static let nekoAddInstalledToHomeScreen = Notification.Name("NekoAddInstalledToHomeScreen")
    static let nekoCancelInstallDownload = Notification.Name("NekoCancelInstallDownload")
}

/// Preview background: pale lavender/blue base, cyan glow top-left,
/// violet glow right, pink glow bottom. Static radial gradients only;
/// no blur filters, so A13 compositing stays cheap.
struct NekoGlassBackground: View {
    // v1.5: colors sampled from the approved preview itself
    // (top #8badd9, mid #787cc4, lower-left cyan #54a1d7,
    // violet #8d82cb, pink accents) instead of v1.4's washed
    // pastel. Static gradients only; no live blur.
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.55, green: 0.68, blue: 0.85),
                    Color(red: 0.47, green: 0.49, blue: 0.77),
                    Color(red: 0.40, green: 0.55, blue: 0.82)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing)
            RadialGradient(colors: [Color(red: 0.35, green: 0.85, blue: 1.0).opacity(0.85), .clear],
                           center: UnitPoint(x: 0.05, y: 0.02), startRadius: 0, endRadius: 560)
            RadialGradient(colors: [Color(red: 0.62, green: 0.42, blue: 1.0).opacity(0.80), .clear],
                           center: UnitPoint(x: 0.98, y: 0.30), startRadius: 0, endRadius: 600)
            RadialGradient(colors: [Color(red: 1.0, green: 0.45, blue: 0.85).opacity(0.70), .clear],
                           center: UnitPoint(x: 0.20, y: 1.02), startRadius: 0, endRadius: 560)
            RadialGradient(colors: [Color(red: 0.33, green: 0.63, blue: 0.84).opacity(0.75), .clear],
                           center: UnitPoint(x: 0.88, y: 0.98), startRadius: 0, endRadius: 500)
        }
        .ignoresSafeArea()
    }
}

struct NekoGlassCard: ViewModifier {
    var cornerRadius: CGFloat = 24
    func body(content: Content) -> some View {
        content
            .background(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(NekoTheme.cardFill))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(NekoTheme.cardStroke, lineWidth: 1))
    }
}

extension View {
    func nekoGlassCard(cornerRadius: CGFloat = 24) -> some View {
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

/// The real Neko Loader logo (same Liquid Glass Neko as the app icon),
/// bundled as the NekoLogo image asset by the patch script.
struct NekoLogo: View {
    var size: CGFloat = 52
    var body: some View {
        Image("NekoLogo")
            .resizable().scaledToFill()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .stroke(Color.white.opacity(0.7), lineWidth: 1))
    }
}

struct NekoSearchField: View {
    @Binding var query: String
    var placeholder: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(NekoTheme.ink.opacity(0.55))
            TextField(placeholder, text: $query)
                .foregroundStyle(NekoTheme.ink)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(NekoTheme.ink.opacity(0.5))
                }.buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 13)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(Color.white.opacity(0.45)))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .stroke(NekoTheme.cardStroke, lineWidth: 1))
    }
}

struct NekoGradientButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(NekoTheme.dot(17))
                .foregroundStyle(.white)
                .padding(.horizontal, 18).padding(.vertical, 11)
                .background(Capsule().fill(NekoTheme.gradient))
                .overlay(Capsule().stroke(Color.white.opacity(0.6), lineWidth: 1))
        }.buttonStyle(.plain)
    }
}

struct NekoPill: View {
    let title: String
    let icon: String
    var body: some View {
        Label(title, systemImage: icon)
            .font(.footnote.weight(.semibold)).foregroundStyle(NekoTheme.ink)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(Capsule().fill(Color.white.opacity(0.5)))
            .overlay(Capsule().stroke(NekoTheme.cardStroke, lineWidth: 1))
    }
}

// MARK: - In-app refresh (no visible switch to SideStore)
// Evidence: SideStoreSupport.framework (embedded in this app) exposes
// the public RefreshAllAppsIntent; its perform() runs the built-in
// SideStore refresh in a LiveProcess extension over XPC and reports
// progress/completion back, without launching the SideStore guest UI
// (LCUtils.openSideStore is the old visible-switch path). We call the
// intent directly and show status inside Neko Loader. iOS 17+ only;
// older systems fall back to opening SideStore.

@MainActor
final class NekoRefreshModel: ObservableObject {
    static let shared = NekoRefreshModel()
    @Published var isRefreshing = false
    @Published var status = "Ready"
    @Published var lastResult: String? = nil
    private var refreshGeneration = 0

    func refreshNow() {
        guard !isRefreshing else { return }
        if #available(iOS 17.0, *) {
            isRefreshing = true
            status = "Refreshing inside Neko Loader…"
            lastResult = nil
            refreshGeneration += 1
            let generation = refreshGeneration
            Task {
                do {
                    _ = try await RefreshAllAppsIntent().perform()
                    guard generation == refreshGeneration else { return }
                    status = "All apps have been refreshed."
                    lastResult = "Success • expiry reset to 7 days"
                } catch {
                    guard generation == refreshGeneration else { return }
                    status = "Refresh failed"
                    lastResult = error.localizedDescription
                }
                isRefreshing = false
            }
            // Watchdog: never leave Refresh buttons disabled forever
            // if the refresh intent hangs (v1.7.1 button audit).
            Task {
                try? await Task.sleep(nanoseconds: 180_000_000_000)
                guard generation == refreshGeneration, isRefreshing else { return }
                refreshGeneration += 1
                isRefreshing = false
                status = "Refresh timed out"
                lastResult = "No answer after 3 minutes. Check Wi-Fi and LocalDevVPN, then tap Refresh Now again."
            }
        } else {
            status = "Opening SideStore (in-app refresh needs iOS 17+)"
            LCUtils.openSideStore()
        }
    }
}


// MARK: - Guardian automation center (honest iOS limits)
// v1.7: LocalDevVPN no longer opens automatically when Neko Loader
// launches, returns to the foreground, or Wi-Fi connects (device
// request: the daily Shortcuts automation already handles refresh,
// and being yanked into LocalDevVPN on open was unwanted). This
// model only reports status (Wi-Fi, due/expiry, log) and runs
// refresh when explicitly asked: the manual Guardian buttons, or
// the livecontainer://neko-refresh URL the Shortcuts automation
// calls. The only localdevvpn:// open left is the manual
// "Connect LocalDevVPN + Refresh" button tap.

@MainActor
final class NekoAutoRefreshModel: ObservableObject {
    static let shared = NekoAutoRefreshModel()
    @Published var wifiConnected = false
    @Published var log: [String] = []
    private let monitor = NWPathMonitor()
    private var started = false

    var scheduleHour: Int { UserDefaults.standard.object(forKey: "NekoGuardianHour") as? Int ?? 3 }
    var lastRefresh: Date? { UserDefaults.standard.object(forKey: "NekoLastRefresh") as? Date }
    var isDue: Bool {
        guard let last = lastRefresh else { return true }
        return Date().timeIntervalSince(last) > 20 * 3600
    }

    func start() {
        guard !started else { return }
        started = true
        log = UserDefaults.standard.stringArray(forKey: "NekoGuardianLog") ?? []
        // Status only: never auto-open LocalDevVPN or auto-refresh
        // on launch/foreground/Wi-Fi (v1.7). Clear any stale manual
        // pending flag left by an older version.
        UserDefaults.standard.set(false, forKey: "NekoPendingVPNRefresh")
        monitor.pathUpdateHandler = { [weak self] path in
            let wifi = path.status == .satisfied && path.usesInterfaceType(.wifi)
            Task { @MainActor in
                self?.wifiConnected = wifi
            }
        }
        monitor.start(queue: DispatchQueue(label: "neko.wifi"))
    }

    func addLog(_ entry: String) {
        let stamp = DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .short)
        log.insert("\(stamp) • \(entry)", at: 0)
        log = Array(log.prefix(20))
        UserDefaults.standard.set(log, forKey: "NekoGuardianLog")
    }

    /// Manual only (Guardian button tap): open LocalDevVPN, then
    /// refresh when its callback returns here, or after a short
    /// wait if the user switches back manually. Never called
    /// automatically on launch/foreground/Wi-Fi.
    func connectVPNAndRefresh() {
        UserDefaults.standard.set(true, forKey: "NekoPendingVPNRefresh")
        addLog("Manual: connecting LocalDevVPN, then refreshing")
        if let url = URL(string: "localdevvpn://enable?scheme=livecontainer") {
            UIApplication.shared.open(url) { opened in
                Task { @MainActor in
                    if !opened {
                        self.addLog("LocalDevVPN URL scheme unavailable; connect it manually, then tap Refresh Now")
                        UserDefaults.standard.set(false, forKey: "NekoPendingVPNRefresh")
                    }
                }
            }
        }
        Task {
            try? await Task.sleep(nanoseconds: 8_000_000_000)
            if UserDefaults.standard.bool(forKey: "NekoPendingVPNRefresh") {
                UserDefaults.standard.set(false, forKey: "NekoPendingVPNRefresh")
                addLog("Manual: LocalDevVPN step done, refreshing")
                runRefresh(retry: true)
            }
        }
    }

    /// LocalDevVPN callback after the manual button: consume the
    /// pending flag once and refresh. Returns true if consumed.
    func handleManualVPNReturn() -> Bool {
        guard UserDefaults.standard.bool(forKey: "NekoPendingVPNRefresh") else { return false }
        UserDefaults.standard.set(false, forKey: "NekoPendingVPNRefresh")
        addLog("Manual: returned from LocalDevVPN, refreshing")
        runRefresh(retry: true)
        return true
    }

    func runRefresh(retry: Bool) {
        NekoRefreshModel.shared.refreshNow()
        Task {
            while NekoRefreshModel.shared.isRefreshing {
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
            if NekoRefreshModel.shared.lastResult?.hasPrefix("Success") == true {
                UserDefaults.standard.set(Date(), forKey: "NekoLastRefresh")
                addLog("Refresh success; expiry reset to 7 days")
                notify(title: "Neko Loader refreshed", body: "All apps refreshed. Expiry reset to 7 days.")
            } else if retry {
                addLog("Refresh failed once; retrying in 10 seconds")
                try? await Task.sleep(nanoseconds: 10_000_000_000)
                runRefresh(retry: false)
            } else {
                addLog("Refresh failed: \(NekoRefreshModel.shared.lastResult ?? "unknown error")")
                notify(title: "Neko Loader refresh failed",
                       body: NekoRefreshModel.shared.lastResult ?? "Open Guardian for details.")
            }
        }
    }

    func notify(title: String, body: String) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = title; content.body = body
            center.add(UNNotificationRequest(identifier: UUID().uuidString,
                                             content: content, trigger: nil))
        }
    }

}

// MARK: - My Apps (preview: title row, search, centered cards)

struct NekoMyAppsHeader: View {
    let appCount: Int
    @Binding var query: String
    let onInstall: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("My Apps").font(NekoTheme.dot(34)).foregroundStyle(NekoTheme.ink)
                    Text(appCount == 1 ? "1 app installed" : "\(appCount) apps installed")
                        .font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.65))
                }
                Spacer()
                NekoPill(title: "Refresh in 7 days", icon: "clock.arrow.circlepath")
                NekoGradientButton(title: "Install IPA", icon: "plus", action: onInstall)
            }
            NekoSearchField(query: $query, placeholder: "Search apps")
        }
    }
}

/// Preview app card: centered big icon, name, version, pill Open.
struct NekoAppCard: View {
    @ObservedObject var app: LCAppModel
    let onOpen: () -> Void
    var onUninstall: () -> Void = {}
    // v1.7: every menu item is a Button wired to LCAppListView's
    // upstream paths. A NavigationLink inside a SwiftUI Menu is not
    // reliably tappable on iOS (v1.6 device report: App Settings in
    // the three-dot menu did nothing), so settings/home-screen/copy
    // are callbacks, never links inside the menu.
    // Declaration order must match the grid call sites (memberwise init).
    var onOpenSettings: () -> Void = {}
    var onAddToHomeScreen: () -> Void = {}
    var onCopyLaunchURL: () -> Bool = { false }
    var onOpenMultitask: () -> Void = {}
    var onOpenDataFolder: () -> Bool = { false }
    @AppStorage("darkModeIcon", store: LCUtils.appGroupUserDefault) private var darkModeIcon = false
    @State private var showUninstallConfirm = false
    @State private var uninstallError: String?
    @State private var showLaunchURLCopied = false
    @State private var menuActionError: String?

    /// Shared by the three-dot Menu and the long-press context menu
    /// (upstream LCAppBanner long-press parity). Flat items on
    /// purpose: tappability beats nested submenus.
    @ViewBuilder
    private func appMenuItems() -> some View {
        Button { onOpen() } label: {
            Label("Open", systemImage: "play.circle.fill")
        }
        if #available(iOS 16.0, *) {
            Button { onOpenMultitask() } label: {
                Label("Open in Multitask", systemImage: "macwindow.badge.plus")
            }
        }
        Button { onOpenSettings() } label: {
            Label("App Settings", systemImage: "gearshape.fill")
        }
        Button { onAddToHomeScreen() } label: {
            Label("Add to Home Screen", systemImage: "plus.app")
        }
        Button {
            if onCopyLaunchURL() { showLaunchURLCopied = true }
            else { menuActionError = "Could not copy the launch URL for \(app.displayName)." }
        } label: {
            Label("Copy Launch URL", systemImage: "link")
        }
        if !app.uiIsShared, app.uiSelectedContainer != nil {
            Button {
                if !onOpenDataFolder() {
                    menuActionError = "Could not open the data folder for \(app.displayName) in Files."
                }
            } label: {
                Label("Open Data Folder", systemImage: "folder.fill")
            }
        }
        Divider()
        if !app.uiIsShared {
            Button(role: .destructive) {
                showUninstallConfirm = true
            } label: {
                Label("Uninstall", systemImage: "trash.fill")
            }
        }
    }
    var body: some View {
        VStack(spacing: 10) {
            IconImageView(icon: app.appInfo.iconIsDarkIcon(darkModeIcon))
                .frame(width: 76, height: 76)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            VStack(spacing: 2) {
                Text(app.displayName)
                    .font(NekoTheme.dot(20)).foregroundStyle(NekoTheme.ink).lineLimit(1)
                Text("v\(app.version)")
                    .font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.6)).lineLimit(1)
                if app.isAppRunning {
                    Label("Running", systemImage: "play.circle.fill")
                        .font(.caption.weight(.semibold)).foregroundStyle(.green)
                }
            }
            Button(action: onOpen) {
                Text(app.isSigningInProgress ? "Signing…" : "Open")
                    .font(NekoTheme.dot(18)).foregroundStyle(.white)
                    .frame(width: 118).padding(.vertical, 10)
                    .background(Capsule().fill(NekoTheme.gradient))
                    .overlay(Capsule().stroke(Color.white.opacity(0.6), lineWidth: 1))
            }.buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22).padding(.horizontal, 14)
        .nekoGlassCard()
        .overlay(alignment: .topTrailing) {
            Menu {
                appMenuItems()
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(NekoTheme.ink)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.white.opacity(0.85)))
                    .overlay(Circle().stroke(NekoTheme.ink.opacity(0.25), lineWidth: 1))
                    .shadow(color: Color.black.opacity(0.15), radius: 4, y: 2)
                    .contentShape(Circle())
            }
            .tint(NekoTheme.ink)
            .padding(10)
            .accessibilityLabel("App options for \(app.displayName)")
        }
        .contextMenu { appMenuItems() }
        .alert("Launch URL copied", isPresented: $showLaunchURLCopied) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Paste it into a Shortcuts 'Open URLs' action or a browser to launch \(app.displayName) directly.")
        }
        .alert("Something went wrong", isPresented: Binding(
            get: { menuActionError != nil },
            set: { if !$0 { menuActionError = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(menuActionError ?? "")
        }
        .alert("Uninstall \(app.displayName)?", isPresented: $showUninstallConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Uninstall", role: .destructive) { uninstall() }
        } message: {
            Text("This deletes \(app.displayName) and its data from Neko Loader. Other apps are not affected.")
        }
        .alert("Uninstall failed", isPresented: Binding(
            get: { uninstallError != nil },
            set: { if !$0 { uninstallError = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(uninstallError ?? "")
        }
    }

    /// Same deletion path as upstream LCAppBanner uninstall():
    /// remove the guest bundle, its data containers and keychain,
    /// then drop the model from the My Apps grid.
    private func uninstall() {
        do {
            guard let bundlePath = app.appInfo.bundlePath() else {
                throw CocoaError(.fileNoSuchFile)
            }
            let fm = FileManager.default
            let containers = app.appInfo.containers
            try fm.removeItem(atPath: bundlePath)
            for container in containers {
                let dataUUID = container.folderName
                try? fm.removeItem(at: LCPath.dataPath.appendingPathComponent(dataUUID))
                LCUtils.removeAppKeychain(dataUUID: dataUUID)
                DataManager.shared.model.appDataFolderNames.removeAll { $0 == dataUUID }
            }
            onUninstall()
        } catch {
            uninstallError = error.localizedDescription
        }
    }
}

// MARK: - Sources (preview: title + JSON pill + Add Website,
// search, category chips, centered catalog cards)

struct NekoSourcesHeader: View {
    @Binding var query: String
    @Binding var category: String
    var showCategories = true
    let onAddWebsite: () -> Void
    private let categories = ["All", "Games", "Apps", "Emulators", "Utilities", "Updates"]
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sources").font(NekoTheme.dot(34)).foregroundStyle(NekoTheme.ink)
                    Text("Website Catalog • Updated today")
                        .font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.65))
                }
                Spacer()
                NekoPill(title: "JSON Source Connected", icon: "checkmark.circle.fill")
                NekoGradientButton(title: "Manage Sources", icon: "list.bullet", action: onAddWebsite)
            }
            NekoSearchField(query: $query, placeholder: showCategories ? "Search apps" : "Search sources")
            if showCategories {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(categories, id: \.self) { item in
                        let selected = category == item
                        Button { category = item } label: {
                            Text(item)
                                .font(.subheadline.weight(selected ? .semibold : .regular))
                                .foregroundStyle(selected ? .white : NekoTheme.ink)
                                .padding(.horizontal, 16).padding(.vertical, 8)
                                .background(Capsule().fill(selected
                                    ? AnyShapeStyle(NekoTheme.gradient)
                                    : AnyShapeStyle(Color.white.opacity(0.45))))
                                .overlay(Capsule().stroke(NekoTheme.cardStroke, lineWidth: 1))
                        }.buttonStyle(.plain)
                    }
                }
            }
            }
        }
    }
}

/// One card per added source on the Sources home list (v1.7).
/// Tapping opens that source's own page; apps are never mixed
/// across sources in one grid.
struct NekoSourceListCard: View {
    let name: String
    let subtitle: String
    let iconURL: URL?
    let statusText: String
    let isError: Bool
    let isLoading: Bool
    let onOpen: () -> Void
    let onRefresh: () -> Void
    let onCopyURL: () -> Void
    let onRemove: () -> Void
    var body: some View {
        HStack(spacing: 16) {
            NekoRemoteIcon(url: iconURL)
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(name).font(NekoTheme.dot(21)).foregroundStyle(NekoTheme.ink).lineLimit(1)
                Text(subtitle).font(.footnote).foregroundStyle(NekoTheme.ink.opacity(0.55)).lineLimit(1)
                HStack(spacing: 6) {
                    if isLoading { ProgressView().scaleEffect(0.8) }
                    Label(statusText, systemImage: isError ? "exclamationmark.triangle.fill" : "square.grid.2x2.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(isError ? .orange : NekoTheme.violet)
                        .lineLimit(2)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(NekoTheme.ink.opacity(0.45))
        }
        .padding(18).nekoGlassCard(cornerRadius: 20)
        .contentShape(Rectangle())
        .onTapGesture { onOpen() }
        .overlay(alignment: .topTrailing) {
            Menu {
                Button { onOpen() } label: { Label("Open Source", systemImage: "arrow.right.circle.fill") }
                Button { onRefresh() } label: { Label("Refresh Source", systemImage: "arrow.clockwise") }
                Button { onCopyURL() } label: { Label("Copy Source URL", systemImage: "link") }
                Divider()
                Button(role: .destructive) { onRemove() } label: { Label("Remove Source", systemImage: "trash.fill") }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .bold)).foregroundStyle(NekoTheme.ink)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.white.opacity(0.85)))
                    .overlay(Circle().stroke(NekoTheme.ink.opacity(0.25), lineWidth: 1))
                    .contentShape(Circle())
            }
            .padding(8)
            .accessibilityLabel("Source options for \(name)")
        }
        .contextMenu {
            Button { onOpen() } label: { Label("Open Source", systemImage: "arrow.right.circle.fill") }
            Button { onRefresh() } label: { Label("Refresh Source", systemImage: "arrow.clockwise") }
            Button { onCopyURL() } label: { Label("Copy Source URL", systemImage: "link") }
            Divider()
            Button(role: .destructive) { onRemove() } label: { Label("Remove Source", systemImage: "trash.fill") }
        }
    }
}

/// Category chips shared by the per-source page.
struct NekoCategoryChips: View {
    @Binding var category: String
    private let categories = ["All", "Games", "Apps", "Emulators", "Utilities", "Updates"]
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { item in
                    let selected = category == item
                    Button { category = item } label: {
                        Text(item)
                            .font(.subheadline.weight(selected ? .semibold : .regular))
                            .foregroundStyle(selected ? .white : NekoTheme.ink)
                            .padding(.horizontal, 16).padding(.vertical, 8)
                            .background(Capsule().fill(selected
                                ? AnyShapeStyle(NekoTheme.gradient)
                                : AnyShapeStyle(Color.white.opacity(0.45))))
                            .overlay(Capsule().stroke(NekoTheme.cardStroke, lineWidth: 1))
                    }.buttonStyle(.plain)
                }
            }
        }
    }
}

/// Preview catalog card: centered icon, name, category • version,
/// size, pill Install/Update/Installed.
struct NekoSourceCard: View {
    let app: AltStoreSourceApp
    let sourceName: String
    let isInstalled: Bool
    let onInstall: () -> Void
    var body: some View {
        VStack(spacing: 10) {
            NekoRemoteIcon(url: app.iconURL)
            .frame(width: 76, height: 76)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            VStack(spacing: 2) {
                Text(app.name).font(NekoTheme.dot(20)).foregroundStyle(NekoTheme.ink).lineLimit(1)
                Text(detailLine)
                    .font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.6))
                    .lineLimit(1).multilineTextAlignment(.center)
                Text(sizeLine)
                    .font(.footnote).foregroundStyle(NekoTheme.ink.opacity(0.5)).lineLimit(1)
            }
            Button(action: onInstall) {
                Text(isInstalled ? "Update" : "Install")
                    .font(NekoTheme.dot(18)).foregroundStyle(.white)
                    .frame(width: 118).padding(.vertical, 10)
                    .background(Capsule().fill(isInstalled
                        ? AnyShapeStyle(LinearGradient(colors: [NekoTheme.accent, NekoTheme.violet],
                                                       startPoint: .leading, endPoint: .trailing))
                        : AnyShapeStyle(NekoTheme.gradient)))
                    .overlay(Capsule().stroke(Color.white.opacity(0.6), lineWidth: 1))
            }.buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22).padding(.horizontal, 14)
        .nekoGlassCard()
    }
    private var detailLine: String {
        var parts: [String] = []
        if let subtitle = app.subtitle, !subtitle.isEmpty { parts.append(subtitle) }
        else { parts.append(sourceName) }
        if let version = app.latestVersion?.version { parts.append("v\(version)") }
        return parts.joined(separator: " • ")
    }
    private var sizeLine: String {
        if let size = app.latestVersion?.size {
            return ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
        }
        return app.developerName ?? sourceName
    }
}



// MARK: - Website to JSON (visible Sources entry, v1.7)
// The converter used to be a hidden fallback behind Add Website, so
// there was no visible Website-to-JSON setting. This card + sheet is
// the front door: paste a site, convert, catalog appears in Sources.
// Account/captcha/paywall sites are never bypassed; the sheet shows
// the converter's honest error instead of adding a broken source.

struct NekoWebsiteToJSONCard: View {
    let onConvert: () -> Void
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.system(size: 26, weight: .semibold)).foregroundStyle(.white)
                .frame(width: 58, height: 58)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(NekoTheme.gradient))
            VStack(alignment: .leading, spacing: 3) {
                Text("Website to JSON").font(NekoTheme.dot(22)).foregroundStyle(NekoTheme.ink)
                Text("Paste an IPA website, direct .ipa link, GitHub repo, or source URL — Neko Loader converts it into a native catalog.")
                    .font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.65))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            NekoGradientButton(title: "Convert Website", icon: "link.badge.plus", action: onConvert)
        }
        .padding(18).nekoGlassCard(cornerRadius: 20)
        .contentShape(Rectangle())
        .onTapGesture { onConvert() }
        .accessibilityLabel("Website to JSON: convert a website into a source catalog")
    }
}

struct NekoWebsiteToJSONSheet: View {
    /// Returns nil on success, or an honest error message to show.
    let onConvert: (String) async -> String?
    @Environment(\.dismiss) private var dismiss
    @State private var urlText = ""
    @State private var isConverting = false
    @State private var errorMessage: String?
    @State private var didSucceed = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 14) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 26, weight: .semibold)).foregroundStyle(.white)
                            .frame(width: 58, height: 58)
                            .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(NekoTheme.gradient))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Website to JSON").font(NekoTheme.dot(26)).foregroundStyle(NekoTheme.ink)
                            Text("Turn a website into a repo catalog")
                                .font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.65))
                        }
                        Spacer()
                    }
                    Text("Paste an IPA library website (for example iosgods.com, iosboom.com, or tryipa.com), a direct .ipa link, a GitHub repo, or an AltStore/SideStore source URL. A bare domain works too, no https:// needed. Neko Loader scans its public pages and builds a native catalog in Sources.")
                        .font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.75))
                    Text("Sites that keep downloads behind an account, VIP, captcha, or paywall cannot be converted and are never bypassed — you will see a clear message instead of an empty source.")
                        .font(.footnote).foregroundStyle(NekoTheme.ink.opacity(0.6))

                    HStack(spacing: 10) {
                        TextField("https://example.com", text: $urlText)
                            .textContentType(.URL).keyboardType(.URL)
                            .autocapitalization(.none).autocorrectionDisabled()
                            .foregroundStyle(NekoTheme.ink)
                            .padding(.horizontal, 16).padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Color.white.opacity(0.55)))
                            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(NekoTheme.cardStroke, lineWidth: 1))
                        Button {
                            if let pasted = UIPasteboard.general.string {
                                urlText = pasted.trimmingCharacters(in: .whitespacesAndNewlines)
                            }
                        } label: {
                            Label("Paste", systemImage: "doc.on.clipboard.fill")
                                .font(.subheadline.weight(.semibold)).foregroundStyle(NekoTheme.ink)
                                .padding(.horizontal, 16).padding(.vertical, 14)
                                .background(Capsule().fill(Color.white.opacity(0.55)))
                                .overlay(Capsule().stroke(NekoTheme.cardStroke, lineWidth: 1))
                        }.buttonStyle(.plain)
                    }

                    if didSucceed {
                        Label("Converted and added to Sources. The catalog is now in your Sources list.",
                              systemImage: "checkmark.circle.fill")
                            .font(.subheadline.weight(.semibold)).foregroundStyle(.green)
                            .fixedSize(horizontal: false, vertical: true)
                    } else if let errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .font(.subheadline).foregroundStyle(.orange)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Button {
                        convert()
                    } label: {
                        HStack(spacing: 10) {
                            if isConverting { ProgressView().tint(.white) }
                            Text(isConverting ? "Converting…" : "Convert & Add")
                                .font(NekoTheme.dot(19))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity).padding(.vertical, 16)
                        .background(Capsule().fill(NekoTheme.gradient))
                        .overlay(Capsule().stroke(Color.white.opacity(0.6), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .disabled(isConverting || urlText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(urlText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)

                    if didSucceed {
                        Button("Done") { dismiss() }
                            .font(.headline).foregroundStyle(NekoTheme.violet)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(22)
            }
            .background(NekoGlassBackground())
            .navigationTitle("Website to JSON")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func convert() {
        let raw = urlText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty, !isConverting else { return }
        isConverting = true
        errorMessage = nil
        didSucceed = false
        Task {
            let error = await onConvert(raw)
            isConverting = false
            if let error {
                errorMessage = error
            } else {
                didSucceed = true
            }
        }
    }
}

// MARK: - Install feedback (v1.7.2: visible download/install progress)
// Root cause of "no download animation": upstream progress lived in
// .navigationBarProgressBar, but the own Neko UI hides the navigation
// bar, so installing looked like nothing was happening and there was
// no clear "installed" signal. This floating Liquid Glass card is
// shown by the shell over every tab: downloading / extracting /
// signing stages with an animated gradient bar, then an animated
// checkmark success card (Open / Add to Home Screen / Dismiss) or a
// clear failure card. Static gradients only; no live blur.

@MainActor
final class NekoInstallFeedbackModel: ObservableObject {
    static let shared = NekoInstallFeedbackModel()
    enum Phase { case installing, success, failure }
    @Published var phase: Phase? = nil
    @Published var appName = ""
    @Published var icon: UIImage? = nil
    @Published var progress: Double = 0
    @Published var stage = "Preparing…"
    @Published var detail = ""
    @Published var isUpdate = false
    @Published var relativePath: String? = nil
    @Published var warning: String? = nil
    @Published var errorMessage = ""
    @Published var showHomeButton = false
    private var didDownload = false
    private var dismissWork: DispatchWorkItem?
    private var generation = 0

    func begin(name: String) {
        generation += 1
        dismissWork?.cancel()
        phase = .installing
        appName = name.isEmpty ? "app" : name
        icon = nil
        progress = 0
        stage = "Preparing…"
        detail = ""
        isUpdate = false
        relativePath = nil
        warning = nil
        errorMessage = ""
        showHomeButton = false
        didDownload = false
    }

    /// Remote IPA download (Sources / URL install): mapped into the
    /// first 35% so the bar never jumps backwards when extracting
    /// starts.
    func updateDownload(progress fraction: Double, detail: String) {
        if phase != .installing { begin(name: appName) }
        didDownload = true
        stage = "Downloading IPA…"
        self.detail = detail
        progress = min(max(fraction, 0), 1) * 0.35
    }

    /// Upstream install progress: decompress is 80% of the total,
    /// signing the last 20%.
    func updateInstall(progress fraction: Double) {
        if phase != .installing { begin(name: appName) }
        let clamped = min(max(fraction, 0), 1)
        progress = didDownload ? 0.35 + clamped * 0.65 : clamped
        stage = clamped < 0.8 ? "Extracting IPA…"
            : (clamped < 0.98 ? "Signing app…" : "Finishing up…")
        detail = ""
    }

    func identify(name: String, icon: UIImage?) {
        if !name.isEmpty { appName = name }
        if let icon { self.icon = icon }
    }

    func succeed(name: String, isUpdate: Bool, relativePath: String?,
                 icon: UIImage?, warning: String?, showHomeButton: Bool) {
        generation += 1
        phase = .success
        if !name.isEmpty { appName = name }
        self.isUpdate = isUpdate
        self.relativePath = relativePath
        if let icon { self.icon = icon }
        self.warning = warning
        self.showHomeButton = showHomeButton
        progress = 1
        stage = "Done"
        detail = ""
        // Auto-dismiss if untouched; Open stays tappable while visible.
        let gen = generation
        dismissWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            Task { @MainActor in
                guard let self, self.generation == gen,
                      self.phase == .success else { return }
                self.dismiss()
            }
        }
        dismissWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: work)
    }

    func fail(message: String) {
        generation += 1
        dismissWork?.cancel()
        phase = .failure
        errorMessage = message
        stage = "Install failed"
        detail = ""
    }

    func dismiss() {
        generation += 1
        dismissWork?.cancel()
        phase = nil
    }
}

struct NekoInstallFeedbackCard: View {
    @ObservedObject private var model = NekoInstallFeedbackModel.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var ringAngle: Double = 0
    @State private var shimmer: CGFloat = -1
    @State private var checkProgress: CGFloat = 0
    @State private var appeared = false

    private var stageIcon: String {
        switch model.stage {
        case "Downloading IPA…": return "arrow.down.circle.fill"
        case "Extracting IPA…": return "archivebox.fill"
        case "Signing app…": return "signature"
        case "Finishing up…": return "sparkles"
        default: return "hourglass"
        }
    }

    var body: some View {
        Group {
            if let phase = model.phase {
                card(phase: phase)
                    .scaleEffect(appeared || reduceMotion ? 1 : 0.94)
                    .opacity(appeared ? 1 : 0)
                    .onAppear {
                        withAnimation(reduceMotion ? .easeOut(duration: 0.2)
                                      : .spring(response: 0.45, dampingFraction: 0.82)) {
                            appeared = true
                        }
                        startLoops()
                        if phase == .success { animateCheck() }
                    }
                    .onChange(of: model.phase) { newPhase in
                        if newPhase == .success { animateCheck() }
                    }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("neko-install-feedback")
    }

    private func startLoops() {
        guard !reduceMotion else { return }
        withAnimation(.linear(duration: 1.6).repeatForever(autoreverses: false)) {
            ringAngle = 360
        }
        withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
            shimmer = 2
        }
    }

    private func animateCheck() {
        checkProgress = 0
        withAnimation(reduceMotion ? .easeOut(duration: 0.2)
                      : .easeOut(duration: 0.55).delay(0.1)) {
            checkProgress = 1
        }
    }

    @ViewBuilder
    private func card(phase: NekoInstallFeedbackModel.Phase) -> some View {
        HStack(alignment: .center, spacing: 16) {
            leadingVisual(phase: phase)
            VStack(alignment: .leading, spacing: 6) {
                switch phase {
                case .installing: installingText
                case .success: successText
                case .failure: failureText
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailingActions(phase: phase)
        }
        .padding(18)
        .frame(maxWidth: 560)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.white.opacity(0.78)))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(phase == .failure
                        ? AnyShapeStyle(LinearGradient(
                            colors: [.orange, .red],
                            startPoint: .leading, endPoint: .trailing))
                        : AnyShapeStyle(NekoTheme.gradient),
                        lineWidth: 1.5))
        .shadow(color: NekoTheme.violet.opacity(0.35), radius: 18, y: 8)
        .padding(.horizontal, 18)
        .padding(.bottom, 18)
    }

    @ViewBuilder
    private func leadingVisual(phase: NekoInstallFeedbackModel.Phase) -> some View {
        ZStack {
            if phase == .installing {
                Circle()
                    .trim(from: 0, to: 0.72)
                    .stroke(NekoTheme.gradient,
                            style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                    .frame(width: 76, height: 76)
                    .rotationEffect(.degrees(ringAngle))
            }
            if phase == .success {
                checkmark
            } else if let icon = model.icon {
                Image(uiImage: icon).resizable().scaledToFill()
                    .frame(width: 62, height: 62)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.8), lineWidth: 1))
            } else if phase == .failure {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(LinearGradient(
                        colors: [.orange, .red],
                        startPoint: .top, endPoint: .bottom))
                    .frame(width: 62, height: 62)
            } else {
                NekoLogo(size: 62)
            }
        }
        .frame(width: 78, height: 78)
    }

    private var checkmark: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: checkProgress)
                .stroke(LinearGradient(colors: [.green, Color(red: 0.1, green: 0.8, blue: 0.6)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .frame(width: 64, height: 64)
                .rotationEffect(.degrees(-90))
            Path { path in
                path.move(to: CGPoint(x: 18, y: 33))
                path.addLine(to: CGPoint(x: 28, y: 43))
                path.addLine(to: CGPoint(x: 47, y: 22))
            }
            .trim(from: 0, to: checkProgress)
            .stroke(Color.green,
                    style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
            .frame(width: 64, height: 64)
        }
        .frame(width: 78, height: 78)
    }

    private var installingText: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text("Installing \(model.appName)")
                    .font(NekoTheme.dot(21)).foregroundStyle(NekoTheme.ink)
                    .lineLimit(1)
                Spacer()
                Text("\(Int((model.progress * 100).rounded()))%")
                    .font(NekoTheme.dot(26)).foregroundStyle(NekoTheme.violet)
                    .animation(.easeOut(duration: 0.3), value: model.progress)
            }
            progressBar
            HStack(spacing: 6) {
                Image(systemName: stageIcon)
                    .foregroundStyle(NekoTheme.violet)
                Text(model.detail.isEmpty ? model.stage
                     : "\(model.stage) \(model.detail)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(NekoTheme.ink.opacity(0.75))
                    .lineLimit(1)
            }
            .id(model.stage)
            .transition(.opacity)
            .animation(.easeInOut(duration: 0.25), value: model.stage)
        }
    }

    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.45))
                Capsule().fill(NekoTheme.gradient)
                    .frame(width: max(10, geo.size.width * CGFloat(model.progress)))
                    .overlay(
                        Capsule()
                            .fill(LinearGradient(
                                colors: [.clear, Color.white.opacity(0.65), .clear],
                                startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * 0.35)
                            .offset(x: geo.size.width * shimmer * 0.5)
                            .clipShape(Capsule()))
                    .animation(.easeOut(duration: 0.35), value: model.progress)
            }
        }
        .frame(height: 12)
    }

    private var successText: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(model.isUpdate ? "Updated \(model.appName)"
                                 : "Installed \(model.appName)")
                .font(NekoTheme.dot(22)).foregroundStyle(NekoTheme.ink)
                .lineLimit(2)
            Text(model.warning ?? "Ready in My Apps.")
                .font(.subheadline)
                .foregroundStyle(model.warning == nil
                                 ? NekoTheme.ink.opacity(0.7) : .orange)
                .lineLimit(3)
        }
    }

    private var failureText: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Install failed")
                .font(NekoTheme.dot(22)).foregroundStyle(NekoTheme.ink)
            Text(model.errorMessage)
                .font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.75))
                .lineLimit(4)
        }
    }

    @ViewBuilder
    private func trailingActions(phase: NekoInstallFeedbackModel.Phase) -> some View {
        switch phase {
        case .installing:
            if model.stage == "Downloading IPA…" {
                Button("Cancel") {
                    NotificationCenter.default.post(
                        name: .nekoCancelInstallDownload, object: nil)
                }
                .font(.subheadline.weight(.semibold)).foregroundStyle(.red)
                .buttonStyle(NekoPressButtonStyle())
            }
        case .success:
            VStack(spacing: 8) {
                Button {
                    if let path = model.relativePath {
                        NotificationCenter.default.post(
                            name: .nekoOpenInstalledApp, object: nil,
                            userInfo: ["relativePath": path])
                    }
                    model.dismiss()
                } label: {
                    Label("Open", systemImage: "play.fill")
                        .font(NekoTheme.dot(17)).foregroundStyle(.white)
                        .padding(.horizontal, 20).padding(.vertical, 10)
                        .background(Capsule().fill(NekoTheme.gradient))
                }.buttonStyle(NekoPressButtonStyle())
                if model.showHomeButton, let path = model.relativePath {
                    Button {
                        NotificationCenter.default.post(
                            name: .nekoAddInstalledToHomeScreen, object: nil,
                            userInfo: ["relativePath": path])
                        model.dismiss()
                    } label: {
                        Label("Add to Home Screen", systemImage: "plus.app")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(NekoTheme.violet)
                    }.buttonStyle(NekoPressButtonStyle())
                }
                Button("Dismiss") { model.dismiss() }
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(NekoTheme.ink.opacity(0.6))
                    .buttonStyle(NekoPressButtonStyle())
            }
        case .failure:
            Button("Dismiss") { model.dismiss() }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(NekoTheme.violet)
                .buttonStyle(NekoPressButtonStyle())
        }
    }
}


// MARK: - Direct-launch cover (Home Screen icon -> guest app, v1.7)
// Guest apps run inside this host process, so iOS must open Neko
// Loader to execute a Home Screen shortcut; that cannot be removed.
// What this removes is the visible Neko Loader UI: a launch cover
// (guest icon + Opening…) replaces My Apps/sidebar while the guest
// launches automatically, with no extra tap. On failure the cover
// dismisses and the existing error shows in My Apps.

@MainActor
final class NekoDirectLaunchModel: ObservableObject {
    static let shared = NekoDirectLaunchModel()
    @Published var isCovering = false
    @Published var appName = ""
    @Published var icon: UIImage?
    private var timeoutWork: DispatchWorkItem?

    func begin(url: URL) {
        guard url.host?.lowercased() == "livecontainer-launch" else { return }
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let bundleName = components?.queryItems?
            .first(where: { $0.name == "bundle-name" })?.value
        guard let bundleName, bundleName != "ui" else { return }
        let model = DataManager.shared.model
        let app = (model.apps + model.hiddenApps)
            .first(where: { $0.appInfo.relativeBundlePath == bundleName })
        appName = app?.displayName ?? "app"
        icon = app?.appInfo.iconIsDarkIcon(false)
        isCovering = true
        timeoutWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            Task { @MainActor in self?.finish() }
        }
        timeoutWork = work
        // Safety: never trap the user on the cover if launch stalls.
        DispatchQueue.main.asyncAfter(deadline: .now() + 45, execute: work)
    }

    func finish() {
        timeoutWork?.cancel()
        timeoutWork = nil
        isCovering = false
    }
}

struct NekoDirectLaunchCover: View {
    @ObservedObject private var launch = NekoDirectLaunchModel.shared
    var body: some View {
        ZStack {
            NekoGlassBackground()
            VStack(spacing: 18) {
                if let icon = launch.icon {
                    Image(uiImage: icon).resizable().scaledToFill()
                        .frame(width: 104, height: 104)
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .stroke(Color.white.opacity(0.7), lineWidth: 1))
                        .shadow(color: Color.black.opacity(0.2), radius: 12, y: 6)
                } else {
                    NekoLogo(size: 104)
                }
                Text("Opening \(launch.appName)…")
                    .font(NekoTheme.dot(26)).foregroundStyle(NekoTheme.ink)
                    .multilineTextAlignment(.center)
                ProgressView().tint(NekoTheme.violet)
                Button("Back to Neko Loader") { launch.finish() }
                    .font(.footnote.weight(.semibold)).foregroundStyle(NekoTheme.violet)
                    .padding(.top, 10)
            }
            .padding(28)
        }
        .ignoresSafeArea()
        .accessibilityLabel("Opening \(launch.appName)")
    }
}

// MARK: - Cached remote icons (Sources lag fix)
// AsyncImage re-downloads/decodes on every mount; this cache keeps
// decoded icons in memory so page switches never refetch.
final class NekoIconCache {
    static let shared = NekoIconCache()
    private let cache = NSCache<NSURL, UIImage>()
    func image(for url: URL) -> UIImage? { cache.object(forKey: url as NSURL) }
    func store(_ image: UIImage, for url: URL) { cache.setObject(image, forKey: url as NSURL) }
}

struct NekoRemoteIcon: View {
    let url: URL?
    @State private var image: UIImage? = nil
    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white.opacity(0.5))
                    .overlay(Image(systemName: "app.fill").foregroundStyle(NekoTheme.ink.opacity(0.5)))
            }
        }
        .onAppear { load() }
    }
    private func load() {
        guard image == nil, let url else { return }
        if let cached = NekoIconCache.shared.image(for: url) { image = cached; return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data, let decoded = UIImage(data: data) else { return }
            NekoIconCache.shared.store(decoded, for: url)
            DispatchQueue.main.async { image = decoded }
        }.resume()
    }
}

// MARK: - Auto-Refresh Guardian (preview layout)

struct NekoGuardianView: View {
    @AppStorage("NekoAutoAddToHomeScreen") private var autoAddToHomeScreen = true
    @ObservedObject private var refresh = NekoRefreshModel.shared
    @ObservedObject private var auto = NekoAutoRefreshModel.shared
    @AppStorage("NekoGuardianHour") private var scheduleHour = 3
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Auto-Refresh Guardian").font(NekoTheme.dot(30)).foregroundStyle(NekoTheme.ink)
                        Text("Guardian").font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.65))
                    }
                    Spacer()
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.title2).foregroundStyle(NekoTheme.violet)
                        .frame(width: 48, height: 48)
                        .background(Circle().fill(Color.white.opacity(0.5)))
                        .overlay(Circle().stroke(NekoTheme.cardStroke, lineWidth: 1))
                }

                VStack(spacing: 16) {
                    HStack(spacing: 16) {
                        NekoLogo(size: 84)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Auto-Refresh Guardian").font(NekoTheme.dot(24)).foregroundStyle(NekoTheme.ink)
                            Text("Refresh via Shortcuts automation or manually")
                                .font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.65))
                        }
                        Spacer()
                    }
                    HStack(spacing: 12) {
                        HStack(spacing: 10) {
                            Image(systemName: "calendar.badge.clock").foregroundStyle(NekoTheme.violet)
                            VStack(alignment: .leading, spacing: 1) {
                                Text("Daily • \(String(format: "%02d:00", scheduleHour))").font(.subheadline.weight(.semibold))
                                    .foregroundStyle(NekoTheme.ink)
                                Text("Set this time in Shortcuts").font(.footnote)
                                    .foregroundStyle(NekoTheme.ink.opacity(0.6))
                            }
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Label("7 days", systemImage: "clock")
                                .font(.subheadline.weight(.semibold)).foregroundStyle(NekoTheme.ink)
                            Text("until next refresh").font(.footnote)
                                .foregroundStyle(NekoTheme.ink.opacity(0.6))
                            Label("Protected", systemImage: "checkmark.shield.fill")
                                .font(.footnote.weight(.semibold)).foregroundStyle(.green)
                        }
                    }
                    HStack(spacing: 12) {
                        Label(auto.wifiConnected ? "Wi-Fi connected" : "Wi-Fi not connected",
                              systemImage: auto.wifiConnected ? "wifi" : "wifi.slash")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(auto.wifiConnected ? .green : .orange)
                        Spacer()
                        Text(auto.isDue ? "Refresh due" : "Refreshed today")
                            .font(.footnote.weight(.semibold)).foregroundStyle(NekoTheme.ink)
                    }
                    HStack(spacing: 12) {
                        Text("Daily schedule").font(.subheadline.weight(.semibold))
                            .foregroundStyle(NekoTheme.ink)
                        Spacer()
                        Picker("", selection: $scheduleHour) {
                            ForEach(0..<24, id: \.self) { hour in
                                Text(String(format: "%02d:00", hour)).tag(hour)
                            }
                        }.pickerStyle(.menu).tint(NekoTheme.violet)
                    }
                    Text("LocalDevVPN no longer opens automatically when Neko Loader launches. Daily refresh runs through your Shortcuts automation below, which connects LocalDevVPN itself, or manually with the buttons here. The schedule above is the time to set in that Shortcuts automation; iOS does not let a free-signed app run it by itself while closed.")
                        .font(.footnote).foregroundStyle(NekoTheme.ink.opacity(0.65))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button { auto.connectVPNAndRefresh() } label: {
                        Label("Connect LocalDevVPN + Refresh", systemImage: "bolt.fill")
                            .font(NekoTheme.dot(18)).foregroundStyle(.white)
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(Capsule().fill(NekoTheme.gradient))
                    }.buttonStyle(NekoPressButtonStyle())
                }
                .padding(20).nekoGlassCard()

                guardianRow(title: "Wi-Fi Connected", detail: "Required for refresh")
                guardianRow(title: "LocalDevVPN Ready", detail: "Connect before refreshing")
                guardianRow(title: "Pairing Valid", detail: "Placed from your computer")
                guardianRow(title: "Expiry", detail: "7 days after each refresh")

                Button { refresh.refreshNow() } label: {
                    HStack(spacing: 10) {
                        if refresh.isRefreshing { ProgressView().tint(.white) }
                        Label(refresh.isRefreshing ? "Refreshing…" : "Refresh Now",
                              systemImage: "arrow.clockwise")
                            .font(.headline)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 17)
                    .background(Capsule().fill(NekoTheme.gradient))
                    .overlay(Capsule().stroke(Color.white.opacity(0.6), lineWidth: 1))
                }.buttonStyle(.plain).disabled(refresh.isRefreshing)

                HStack(spacing: 10) {
                    Image(systemName: "clock.arrow.circlepath").foregroundStyle(NekoTheme.ink.opacity(0.6))
                    Text(refresh.status).font(.subheadline).foregroundStyle(NekoTheme.ink)
                    Spacer()
                    if let result = refresh.lastResult {
                        Text(result).font(.footnote.weight(.semibold))
                            .foregroundStyle(result.hasPrefix("Success") ? .green : .red)
                            .lineLimit(2).multilineTextAlignment(.trailing)
                    }
                }
                .padding(16).nekoGlassCard(cornerRadius: 20)

                HStack {
                    Label("Ask to add new apps to Home Screen", systemImage: "square.grid.2x2.fill")
                        .foregroundStyle(NekoTheme.ink)
                    Spacer()
                    Toggle("", isOn: $autoAddToHomeScreen).labelsHidden().tint(NekoTheme.accent)
                }
                .padding(18).nekoGlassCard(cornerRadius: 20)

                VStack(alignment: .leading, spacing: 10) {
                    Text("One-time Shortcuts automation (unattended)").font(NekoTheme.dot(20))
                        .foregroundStyle(NekoTheme.ink)
                    Text("1. Open Shortcuts, tap +, name it Neko Auto Refresh.\n2. Add LocalDevVPN action: Enable (not Toggle).\n3. Add Wait 5 seconds.\n4. Add Refresh All Apps (SideStore action), Show When Run off.\n5. Add Wait 60 seconds, then LocalDevVPN Disable.\n6. Automation tab > + > Time of Day > your schedule > Daily > Run Immediately > choose Neko Auto Refresh. You can also add a Wi-Fi automation for your home network.\nKeep the iPad on and on Wi-Fi; free signing still expires after 7 days if refresh is missed.")
                        .font(.footnote).foregroundStyle(NekoTheme.ink.opacity(0.7))
                    Button {
                        if let url = URL(string: "shortcuts://") { UIApplication.shared.open(url) }
                    } label: {
                        Label("Open Shortcuts to set it up", systemImage: "arrow.up.forward.app.fill")
                            .font(NekoTheme.dot(18)).foregroundStyle(.white)
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(Capsule().fill(NekoTheme.gradient))
                    }.buttonStyle(NekoPressButtonStyle())
                }
                .padding(18).nekoGlassCard(cornerRadius: 20)

                if !auto.log.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Guardian log").font(NekoTheme.dot(20)).foregroundStyle(NekoTheme.ink)
                        ForEach(auto.log.prefix(6), id: \.self) { entry in
                            Text(entry).font(.footnote).foregroundStyle(NekoTheme.ink.opacity(0.7))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18).nekoGlassCard(cornerRadius: 20)
                }

                Button("Open SideStore manually") { LCUtils.openSideStore() }
                    .font(.footnote.weight(.semibold)).foregroundStyle(NekoTheme.violet)
            }
            .padding(22)
        }
        .background(NekoGlassBackground())
    }

    private func guardianRow(title: String, detail: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title2).foregroundStyle(.green)
            Text(title).font(.body.weight(.medium)).foregroundStyle(NekoTheme.ink)
            Spacer()
            Text(detail).font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.6))
        }
        .padding(.horizontal, 18).padding(.vertical, 16)
        .nekoGlassCard(cornerRadius: 20)
    }
}

// MARK: - Tweaks (lightweight own screen; upstream manager on tap)
// The upstream folder view scans/signs eagerly and made sidebar
// switching lag; this screen only lists names, loaded off-main.

struct NekoTweaksView: View {
    @State private var items: [String] = []
    @State private var loaded = false
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Tweaks").font(NekoTheme.dot(34)).foregroundStyle(NekoTheme.ink)
                            Text(loaded ? "\(items.count) tweak files" : "Loading…")
                                .font(.subheadline).foregroundStyle(NekoTheme.ink.opacity(0.65))
                        }
                        Spacer()
                        NavigationLink { LCTweaksView().navigationBarHidden(false) } label: {
                            Label("Manage", systemImage: "wrench.and.screwdriver.fill")
                                .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                                .padding(.horizontal, 18).padding(.vertical, 11)
                                .background(Capsule().fill(NekoTheme.gradient))
                        }.buttonStyle(.plain)
                    }
                    if loaded && items.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "wrench.and.screwdriver")
                                .font(.system(size: 44)).foregroundStyle(NekoTheme.ink.opacity(0.4))
                            Text("No tweaks yet. Tap Manage to import .dylib or .framework tweaks.")
                                .foregroundStyle(NekoTheme.ink.opacity(0.65))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 50)
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 16)], spacing: 16) {
                            ForEach(items, id: \.self) { name in
                                VStack(spacing: 10) {
                                    Image(systemName: name.hasSuffix(".framework")
                                          ? "shippingbox.fill" : "puzzlepiece.extension.fill")
                                        .font(.system(size: 40)).foregroundStyle(NekoTheme.violet)
                                        .frame(width: 76, height: 76)
                                        .background(RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .fill(Color.white.opacity(0.5)))
                                    Text(name).font(NekoTheme.dot(18)).foregroundStyle(NekoTheme.ink)
                                        .lineLimit(2).multilineTextAlignment(.center)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 22).padding(.horizontal, 14)
                                .nekoGlassCard()
                            }
                        }
                    }
                }
                .padding(22)
            }
            .background(NekoGlassBackground())
            .navigationBarHidden(true)
            .onAppear {
                guard !loaded else { return }
                DispatchQueue.global(qos: .userInitiated).async {
                    let names = (try? FileManager.default.contentsOfDirectory(
                        atPath: LCPath.tweakPath.path)) ?? []
                    DispatchQueue.main.async {
                        items = names.sorted()
                        loaded = true
                    }
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

// MARK: - Settings (preview rows; upstream form = Advanced Settings)

struct LCSettingsView: View {
    @AppStorage("NekoAutoAddToHomeScreen") private var autoAddToHomeScreen = true
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 14) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Settings").font(NekoTheme.dot(34)).foregroundStyle(NekoTheme.ink)
                            Text("Customize Neko Loader").font(.subheadline)
                                .foregroundStyle(NekoTheme.ink.opacity(0.65))
                        }
                        Spacer()
                    }
                    .padding(.bottom, 4)

                    navRow(icon: "sun.max.fill", colors: [.pink, .orange],
                           title: "Appearance", detail: "Liquid Glass • System") {
                        NekoAppearanceView()
                    }
                    HStack(spacing: 14) {
                        rowIcon("square.grid.2x2.fill", colors: [.blue, .purple])
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Ask to add new apps to Home Screen").foregroundStyle(NekoTheme.ink)
                            Text("Offer a direct-launch icon after install").font(.footnote)
                                .foregroundStyle(NekoTheme.ink.opacity(0.6))
                        }
                        Spacer()
                        Toggle("", isOn: $autoAddToHomeScreen).labelsHidden().tint(NekoTheme.accent)
                    }
                    .padding(16).nekoGlassCard(cornerRadius: 20)

                    navRow(icon: "heart.fill", colors: [.green, .teal],
                           title: "Health Check", detail: "Verify signatures & certs") {
                        LCJITLessDiagnoseView()
                    }
                    navRow(icon: "icloud.fill", colors: [.blue, .cyan],
                           title: "Backup & Restore", detail: "Data and container options") {
                        LCUpstreamSettingsView()
                    }
                    navRow(icon: "internaldrive.fill", colors: [.purple, .blue],
                           title: "Storage", detail: "App and container sizes") {
                        LCStorageManagementView()
                    }
                    navRow(icon: "doc.text.fill", colors: [.orange, .pink],
                           title: "Crash Logs", detail: "View recent crash reports") {
                        LCUpstreamSettingsView()
                    }
                    navRow(icon: "macwindow.badge.plus", colors: [.indigo, .purple],
                           title: "Multitasking", detail: "Window mode for guest apps") {
                        LCMultitaskSettingView()
                    }
                    navRow(icon: "slider.horizontal.3", colors: [.gray, .blue],
                           title: "Advanced Settings", detail: "Certificates, JIT, data and all upstream options") {
                        LCUpstreamSettingsView()
                    }

                    HStack(spacing: 14) {
                        NekoLogo(size: 48)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("About Neko Loader").foregroundStyle(NekoTheme.ink)
                            Text("Unofficial LiveContainer + SideStore fork • AGPL-3.0")
                                .font(.footnote).foregroundStyle(NekoTheme.ink.opacity(0.6))
                        }
                        Spacer()
                        Button("GitHub") {
                            UIApplication.shared.open(URL(string: "https://github.com/Dreedxxz/Neko-Loader")!)
                        }
                        .font(.subheadline.weight(.semibold)).foregroundStyle(NekoTheme.violet)
                    }
                    .padding(16).nekoGlassCard(cornerRadius: 20)

                    Text("Unofficial fork • AGPL-3.0 • Modified 2026-12-21 • Not endorsed by LiveContainer or SideStore")
                        .font(.footnote).foregroundStyle(NekoTheme.ink.opacity(0.55))
                        .multilineTextAlignment(.center)
                }
                .padding(22)
            }
            .background(NekoGlassBackground())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func rowIcon(_ icon: String, colors: [Color]) -> some View {
        Image(systemName: icon)
            .font(.system(size: 20, weight: .semibold)).foregroundStyle(.white)
            .frame(width: 48, height: 48)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)))
    }
    private func navRow<Destination: View>(icon: String, colors: [Color], title: String, detail: String,
                                            @ViewBuilder destination: @escaping () -> Destination) -> some View {
        NavigationLink(destination: destination().navigationBarHidden(false)) {
            HStack(spacing: 14) {
                rowIcon(icon, colors: colors)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).foregroundStyle(NekoTheme.ink)
                    Text(detail).font(.footnote).foregroundStyle(NekoTheme.ink.opacity(0.6))
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(NekoTheme.ink.opacity(0.45))
            }
            .padding(16).nekoGlassCard(cornerRadius: 20)
        }
        .buttonStyle(.plain)
    }
}

struct NekoAppearanceView: View {
    @AppStorage("darkModeIcon", store: LCUtils.appGroupUserDefault) private var darkModeIcon = false
    @AppStorage("dynamicColors", store: LCUtils.appGroupUserDefault) private var dynamicColors = true
    @AppStorage("LCStrictHiding", store: LCUtils.appGroupUserDefault) private var strictHiding = false
    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                toggleRow("Dark app icons", "Use dark icon variants", $darkModeIcon)
                toggleRow("Dynamic colors", "Tint cards from app icons", $dynamicColors)
                toggleRow("Strict hiding", "Hide locked apps completely", $strictHiding)
            }
            .padding(22)
        }
        .background(NekoGlassBackground())
        .navigationTitle("Appearance")
    }
    private func toggleRow(_ title: String, _ detail: String, _ isOn: Binding<Bool>) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).foregroundStyle(NekoTheme.ink)
                Text(detail).font(.footnote).foregroundStyle(NekoTheme.ink.opacity(0.6))
            }
            Spacer()
            Toggle("", isOn: isOn).labelsHidden().tint(NekoTheme.accent)
        }
        .padding(16).nekoGlassCard(cornerRadius: 20)
    }
}

// MARK: - Shell: preview sidebar, lazy-mount keep-alive screens

struct NekoShellView<Content: View>: View {
    @Binding var selectedTab: LCTabIdentifier
    let showSources: Bool
    let showTweaks: Bool
    @ViewBuilder let content: (LCTabIdentifier) -> Content
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var visited: Set<LCTabIdentifier> = [.apps]
    @State private var showProfile = false
    @ObservedObject private var refresh = NekoRefreshModel.shared
    @ObservedObject private var directLaunch = NekoDirectLaunchModel.shared
    @ObservedObject private var installFeedback = NekoInstallFeedbackModel.shared

    private var tabs: [(LCTabIdentifier, String, String)] {
        var result: [(LCTabIdentifier, String, String)] = [(.apps, "My Apps", "square.grid.2x2.fill")]
        if showSources { result.append((.sources, "Sources", "square.stack.3d.up.fill")) }
        result.append((.guardian, "Guardian", "shield.lefthalf.filled"))
        if showTweaks { result.append((.tweaks, "Tweaks", "slider.horizontal.3")) }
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
        .overlay(alignment: .bottom) {
            if installFeedback.phase != nil {
                NekoInstallFeedbackCard()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(9)
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85),
                   value: installFeedback.phase != nil)
        .overlay {
            if directLaunch.isCovering {
                NekoDirectLaunchCover()
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .onChange(of: selectedTab) { tab in visited.insert(tab) }
        .onOpenURL { url in
            if url.host == "livecontainer-launch" {
                directLaunch.begin(url: url)
            } else if url.host == "neko-refresh" {
                selectedTab = .guardian
                NekoAutoRefreshModel.shared.addLog("Shortcut trigger received; refreshing")
                NekoAutoRefreshModel.shared.runRefresh(retry: true)
            } else {
                // Callback return from the manual Connect LocalDevVPN
                // button only; no-op unless that button set pending.
                _ = NekoAutoRefreshModel.shared.handleManualVPNReturn()
            }
        }
        .onAppear {
            NekoAutoRefreshModel.shared.start()
            // Pre-mount remaining screens one by one after launch idle
            // so first switch to Sources/Tweaks/Settings is already
            // warm instead of paying mount cost on tap.
            for (index, tab) in tabs.enumerated() where !visited.contains(tab.0) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7 + Double(index) * 0.45) {
                    visited.insert(tab.0)
                }
            }
        }
    }

    /// Screens mount lazily on first visit, then stay alive; switching
    /// only flips opacity, so there is no rebuild/reload lag on A13,
    /// and unvisited heavy screens cost nothing at launch.
    private var screens: some View {
        ZStack {
            ForEach(tabs, id: \.0) { tab in
                if visited.contains(tab.0) || selectedTab == tab.0 {
                    content(tab.0)
                        .opacity(selectedTab == tab.0 ? 1 : 0)
                        .allowsHitTesting(selectedTab == tab.0)
                        .accessibilityHidden(selectedTab != tab.0)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                NekoLogo(size: 54)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Neko Loader").font(NekoTheme.dot(21)).foregroundStyle(NekoTheme.ink)
                    Text("Liquid Glass").font(.caption).foregroundStyle(NekoTheme.ink.opacity(0.6))
                }
            }
            .padding(.bottom, 18)

            ForEach(tabs, id: \.0) { tab in
                Button { selectedTab = tab.0 } label: {
                    HStack(spacing: 12) {
                        Image(systemName: tab.2)
                            .font(.system(size: 17, weight: .semibold)).frame(width: 26)
                        Text(tab.1)
                            .font(selectedTab == tab.0 ? NekoTheme.dot(19) : .body)
                        Spacer()
                    }
                    .foregroundStyle(selectedTab == tab.0 ? .white : NekoTheme.ink)
                    .padding(.horizontal, 14).padding(.vertical, 13)
                    .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(selectedTab == tab.0
                              ? AnyShapeStyle(NekoTheme.gradient)
                              : AnyShapeStyle(Color.white.opacity(0.28))))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(NekoTheme.cardStroke, lineWidth: 1))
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
            Button {
                selectedTab = .guardian
                refresh.refreshNow()
            } label: {
                HStack(spacing: 8) {
                    if refresh.isRefreshing { ProgressView().tint(NekoTheme.ink) }
                    Label(refresh.isRefreshing ? "Refreshing…" : "Refresh",
                          systemImage: "arrow.clockwise")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(NekoTheme.ink)
                .frame(maxWidth: .infinity).padding(.vertical, 12)
                .background(Capsule().fill(Color.white.opacity(0.5)))
                .overlay(Capsule().stroke(NekoTheme.cardStroke, lineWidth: 1))
            }.buttonStyle(.plain)
            NekoStorageFooter()
            Button { showProfile = true } label: {
                HStack(spacing: 10) {
                    NekoLogo(size: 38)
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Local User").font(.subheadline.weight(.semibold)).foregroundStyle(NekoTheme.ink)
                        Text("Free Plan").font(.caption).foregroundStyle(NekoTheme.ink.opacity(0.6))
                    }
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(NekoTheme.ink.opacity(0.45))
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.35)))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(NekoTheme.cardStroke, lineWidth: 1))
                .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(NekoPressButtonStyle())
            .padding(.top, 2)
            .sheet(isPresented: $showProfile) {
                NekoProfileView(
                    onGuardian: { showProfile = false; selectedTab = .guardian },
                    onSettings: { showProfile = false; selectedTab = .settings })
            }
        }
        .padding(18)
        .background(Color.white.opacity(0.30))
        .overlay(alignment: .trailing) {
            Rectangle().fill(Color.white.opacity(0.55)).frame(width: 1)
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
                    .foregroundStyle(selectedTab == tab.0 ? .white : NekoTheme.ink.opacity(0.7))
                    .frame(maxWidth: .infinity).padding(.vertical, 9)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(selectedTab == tab.0
                              ? AnyShapeStyle(NekoTheme.gradient)
                              : AnyShapeStyle(Color.clear)))
                }.buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(Color.white.opacity(0.45))
        .overlay(alignment: .top) {
            Rectangle().fill(Color.white.opacity(0.55)).frame(height: 1)
        }
    }
}


// MARK: - Profile (Local User footer is a real button)

struct NekoPressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.75 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct NekoProfileView: View {
    let onGuardian: () -> Void
    let onSettings: () -> Void
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var refresh = NekoRefreshModel.shared
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Profile").font(NekoTheme.dot(32)).foregroundStyle(NekoTheme.ink)
                        Text("Local account on this iPad").font(.subheadline)
                            .foregroundStyle(NekoTheme.ink.opacity(0.65))
                    }
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2).foregroundStyle(NekoTheme.ink.opacity(0.5))
                    }.buttonStyle(NekoPressButtonStyle())
                }
                VStack(spacing: 12) {
                    NekoLogo(size: 92)
                    Text("Local User").font(NekoTheme.dot(26)).foregroundStyle(NekoTheme.ink)
                    Text("Free Plan • Free Apple ID signing").font(.subheadline)
                        .foregroundStyle(NekoTheme.ink.opacity(0.65))
                }
                .frame(maxWidth: .infinity).padding(22).nekoGlassCard()

                profileRow(icon: "person.crop.circle.fill", title: "Account",
                           detail: "Local profile; no Neko Loader account or password is stored here")
                profileRow(icon: "signature", title: "Signing",
                           detail: "Signed with your Apple ID in the installer; credentials are never shown in this app")
                profileRow(icon: "clock.arrow.circlepath", title: "Refresh expiry",
                           detail: refresh.lastResult ?? "Expires 7 days after the last refresh")
                NekoStorageFooter()

                Button { onGuardian() } label: {
                    Label("Auto-Refresh Guardian", systemImage: "shield.lefthalf.filled")
                        .font(NekoTheme.dot(19)).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).padding(.vertical, 16)
                        .background(Capsule().fill(NekoTheme.gradient))
                }.buttonStyle(NekoPressButtonStyle())
                Button { onSettings() } label: {
                    Label("Settings", systemImage: "gearshape.fill")
                        .font(NekoTheme.dot(19)).foregroundStyle(NekoTheme.ink)
                        .frame(maxWidth: .infinity).padding(.vertical, 16)
                        .background(Capsule().fill(Color.white.opacity(0.55)))
                        .overlay(Capsule().stroke(NekoTheme.cardStroke, lineWidth: 1))
                }.buttonStyle(NekoPressButtonStyle())
            }
            .padding(22)
        }
        .background(NekoGlassBackground())
    }
    private func profileRow(icon: String, title: String, detail: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.title2).foregroundStyle(NekoTheme.violet)
                .frame(width: 44, height: 44)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.5)))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.semibold)).foregroundStyle(NekoTheme.ink)
                Text(detail).font(.footnote).foregroundStyle(NekoTheme.ink.opacity(0.65))
            }
            Spacer()
        }
        .padding(16).nekoGlassCard(cornerRadius: 20)
    }
}

struct NekoStorageFooter: View {
    var body: some View {
        let (used, total) = storageInfo()
        VStack(alignment: .leading, spacing: 6) {
            Text("Storage").font(.caption.weight(.semibold)).foregroundStyle(NekoTheme.ink.opacity(0.8))
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.55))
                    Capsule().fill(NekoTheme.gradient)
                        .frame(width: total > 0 ? geo.size.width * CGFloat(used) / CGFloat(total) : 0)
                }
            }.frame(height: 6)
            Text("\(format(used)) of \(format(total))")
                .font(.caption2).foregroundStyle(NekoTheme.ink.opacity(0.6))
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
