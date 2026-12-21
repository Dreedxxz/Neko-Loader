// MARK: - Neko Loader Liquid Glass theme (v1.1)
// Dark navy gradient with cyan/violet/pink glow and translucent glass
// cards. Blur is kept light (materials only, no heavy backdrop filters)
// so it stays smooth on the iPad 9th generation (A13).

enum NekoTheme {
    static let accent = Color(red: 0.35, green: 0.85, blue: 1.0)
    static let violet = Color(red: 0.62, green: 0.45, blue: 1.0)
    static let pink = Color(red: 1.0, green: 0.45, blue: 0.85)
    static let cardStroke = Color.white.opacity(0.18)
}

struct NekoGlassBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.05, blue: 0.14),
                    Color(red: 0.08, green: 0.06, blue: 0.22),
                    Color(red: 0.05, green: 0.10, blue: 0.20)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(NekoTheme.violet.opacity(0.35))
                .frame(width: 420, height: 420)
                .blur(radius: 90)
                .offset(x: -220, y: -260)
            Circle()
                .fill(NekoTheme.accent.opacity(0.28))
                .frame(width: 380, height: 380)
                .blur(radius: 90)
                .offset(x: 260, y: 300)
            Circle()
                .fill(NekoTheme.pink.opacity(0.20))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: 240, y: -300)
        }
        .ignoresSafeArea()
    }
}

struct NekoGlassCard: ViewModifier {
    var cornerRadius: CGFloat = 22
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(NekoTheme.cardStroke, lineWidth: 1)
            )
    }
}

extension View {
    func nekoGlassCard(cornerRadius: CGFloat = 22) -> some View {
        modifier(NekoGlassCard(cornerRadius: cornerRadius))
    }

    /// Liquid Glass backdrop for a tab root. Hides the opaque scroll
    /// background on iOS 16+ so the gradient shows through lists/forms.
    @ViewBuilder
    func nekoGlassBackground() -> some View {
        if #available(iOS 16.0, *) {
            self
                .scrollContentBackground(.hidden)
                .background(NekoGlassBackground())
        } else {
            self.background(NekoGlassBackground())
        }
    }
}

/// Branded header shown at the top of My Apps.
struct NekoMyAppsHeader: View {
    let appCount: Int
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "pawprint.fill")
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(LinearGradient(colors: [NekoTheme.violet, NekoTheme.pink],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                )
            VStack(alignment: .leading, spacing: 2) {
                Text("Neko Loader")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Text(appCount == 1 ? "1 app installed" : "\(appCount) apps installed")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
            }
            Spacer()
            Label("Refresh in 7 days", systemImage: "clock.arrow.circlepath")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(Color.white.opacity(0.12)))
                .overlay(Capsule().stroke(NekoTheme.cardStroke, lineWidth: 1))
        }
        .padding(16)
        .nekoGlassCard()
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

/// Auto-Refresh Guardian screen. Refresh Now opens the built-in
/// SideStore (same path as the SideStore toolbar button) where
/// Refresh All runs; the daily automation itself lives in Shortcuts,
/// which iOS does not let an app create silently.
struct NekoGuardianView: View {
    @AppStorage("NekoGuardianEnabled") private var guardianEnabled = true
    @AppStorage("NekoAutoAddToHomeScreen") private var autoAddToHomeScreen = true

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 14) {
                        Image(systemName: "pawprint.fill")
                            .font(.system(size: 30, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 64, height: 64)
                            .background(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(LinearGradient(colors: [NekoTheme.violet, NekoTheme.accent],
                                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                            )
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Auto-Refresh Guardian")
                                .font(.title3.bold())
                                .foregroundStyle(.white)
                            Text("Keep your apps signed without opening Neko Loader.")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        Spacer()
                        Toggle("", isOn: $guardianEnabled)
                            .labelsHidden()
                            .tint(NekoTheme.accent)
                    }
                    Divider().background(Color.white.opacity(0.15))
                    Label("Daily at 3:00 AM via Shortcuts automation", systemImage: "calendar.badge.clock")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.85))
                    Text("Set it up once: Shortcuts > Automation > Time of Day 3:00 AM > Run Immediately, then Connect LocalDevVPN, Wait 10 seconds, Refresh All Apps, Wait 60 seconds, Disconnect LocalDevVPN. Keep Wi-Fi on; free signing still expires after 7 days if refresh is missed.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.65))
                }
                .padding(18)
                .nekoGlassCard()

                VStack(spacing: 0) {
                    guardianRow(icon: "wifi", title: "Wi-Fi", detail: "Required for refresh")
                    Divider().background(Color.white.opacity(0.12)).padding(.leading, 52)
                    guardianRow(icon: "lock.shield.fill", title: "LocalDevVPN", detail: "Connect before refreshing")
                    Divider().background(Color.white.opacity(0.12)).padding(.leading, 52)
                    guardianRow(icon: "link", title: "Pairing file", detail: "Placed from your computer")
                    Divider().background(Color.white.opacity(0.12)).padding(.leading, 52)
                    guardianRow(icon: "clock.arrow.circlepath", title: "Expiry", detail: "7 days after each refresh")
                }
                .padding(.vertical, 6)
                .nekoGlassCard()

                Button {
                    LCUtils.openSideStore()
                } label: {
                    Label("Refresh Now", systemImage: "arrow.clockwise")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            Capsule().fill(LinearGradient(colors: [NekoTheme.accent, NekoTheme.violet, NekoTheme.pink],
                                                          startPoint: .leading, endPoint: .trailing))
                        )
                }
                .buttonStyle(.plain)

                HStack {
                    Label("Add new apps to Home Screen", systemImage: "square.grid.2x2.fill")
                        .foregroundStyle(.white)
                    Spacer()
                    Toggle("", isOn: $autoAddToHomeScreen)
                        .labelsHidden()
                        .tint(NekoTheme.accent)
                }
                .padding(16)
                .nekoGlassCard()
            }
            .padding()
        }
        .nekoGlassBackground()
        .navigationTitle("Auto-Refresh Guardian")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func guardianRow(icon: String, title: String, detail: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(NekoTheme.accent)
                .frame(width: 38, height: 38)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white.opacity(0.10)))
            VStack(alignment: .leading, spacing: 1) {
                Text(title).foregroundStyle(.white)
                Text(detail).font(.footnote).foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color.green.opacity(0.9))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}

// MARK: - Neko Loader v1.2 full redesign shell
// Replaces the upstream top-tab layout with the preview layout: glass
// left sidebar (logo, My Apps/Sources/Tweaks/Settings, storage) on
// regular width, glass bottom bar on compact width. Existing upstream
// screens are embedded unchanged so guest launch/install, Sources,
// Tweaks and Settings behavior and data are preserved.

struct NekoShellView<Content: View>: View {
    @Binding var selectedTab: LCTabIdentifier
    let showSources: Bool
    let showTweaks: Bool
    @ViewBuilder let content: (LCTabIdentifier) -> Content
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var tabs: [(LCTabIdentifier, String, String)] {
        var result: [(LCTabIdentifier, String, String)] = []
        result.append((.apps, "My Apps", "square.grid.2x2.fill"))
        if showSources { result.append((.sources, "Sources", "books.vertical.fill")) }
        if showTweaks { result.append((.tweaks, "Tweaks", "wrench.and.screwdriver.fill")) }
        result.append((.settings, "Settings", "gearshape.fill"))
        return result
    }

    var body: some View {
        GeometryReader { geo in
            if sizeClass == .regular && geo.size.width > 700 {
                HStack(spacing: 0) {
                    sidebar
                        .frame(width: 248)
                    content(selectedTab)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else {
                VStack(spacing: 0) {
                    content(selectedTab)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    bottomBar
                }
            }
        }
        .background(NekoGlassBackground())
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                pawLogo(size: 52)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Neko Loader")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("Liquid Glass")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
            .padding(.bottom, 18)

            ForEach(tabs, id: \.0) { tab in
                Button {
                    selectedTab = tab.0
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: tab.2)
                            .font(.system(size: 17, weight: .semibold))
                            .frame(width: 26)
                        Text(tab.1)
                            .font(.body.weight(selectedTab == tab.0 ? .semibold : .regular))
                        Spacer()
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(selectedTab == tab.0
                                  ? AnyShapeStyle(LinearGradient(colors: [NekoTheme.violet.opacity(0.75), NekoTheme.pink.opacity(0.55)],
                                                                 startPoint: .leading, endPoint: .trailing))
                                  : AnyShapeStyle(Color.white.opacity(0.05)))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.white.opacity(selectedTab == tab.0 ? 0.35 : 0.10), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }

            Spacer()
            NekoStorageFooter()
        }
        .padding(18)
        .background(Color.white.opacity(0.06))
        .overlay(alignment: .trailing) {
            Rectangle().fill(Color.white.opacity(0.12)).frame(width: 1)
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 6) {
            ForEach(tabs, id: \.0) { tab in
                Button {
                    selectedTab = tab.0
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.2)
                            .font(.system(size: 19, weight: .semibold))
                        Text(tab.1)
                            .font(.caption2.weight(selectedTab == tab.0 ? .semibold : .regular))
                    }
                    .foregroundStyle(selectedTab == tab.0 ? .white : .white.opacity(0.6))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(selectedTab == tab.0 ? Color.white.opacity(0.16) : Color.clear)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Rectangle().fill(Color.white.opacity(0.12)).frame(height: 1)
        }
    }

    private func pawLogo(size: CGFloat) -> some View {
        Image(systemName: "pawprint.fill")
            .font(.system(size: size * 0.5, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
                    .fill(LinearGradient(colors: [NekoTheme.violet, NekoTheme.pink, NekoTheme.accent],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
            )
            .overlay(
                RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
                    .stroke(Color.white.opacity(0.35), lineWidth: 1)
            )
    }
}

struct NekoStorageFooter: View {
    var body: some View {
        let (used, total) = storageInfo()
        VStack(alignment: .leading, spacing: 6) {
            Text("Storage")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.75))
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.14))
                    Capsule()
                        .fill(LinearGradient(colors: [NekoTheme.accent, NekoTheme.violet, NekoTheme.pink],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: total > 0 ? geo.size.width * CGFloat(used) / CGFloat(total) : 0)
                }
            }
            .frame(height: 6)
            Text("\(format(used)) of \(format(total))")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.55))
        }
        .padding(14)
        .nekoGlassCard(cornerRadius: 18)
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

/// Sources catalog header with category chips (preview layout). Chips
/// drive the existing search field, so filtering stays real.
struct NekoSourcesHeader: View {
    @Binding var query: String
    private let categories = ["All", "Games", "Apps", "Emulators", "Utilities", "Updates"]
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Website Catalog")
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                    Text("Paste a website or source URL with Add Source; Neko Loader converts it into a native catalog.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.65))
                }
                Spacer()
                Label("JSON Source Connected", systemImage: "checkmark.circle.fill")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(Color.green.opacity(0.35)))
                    .overlay(Capsule().stroke(Color.white.opacity(0.25), lineWidth: 1))
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(categories, id: \.self) { category in
                        let selected = (category == "All" && query.isEmpty) || query == category
                        Button {
                            query = category == "All" ? "" : category
                        } label: {
                            Text(category)
                                .font(.subheadline.weight(selected ? .semibold : .regular))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule().fill(selected
                                                   ? AnyShapeStyle(LinearGradient(colors: [NekoTheme.pink, NekoTheme.violet],
                                                                                  startPoint: .leading, endPoint: .trailing))
                                                   : AnyShapeStyle(Color.white.opacity(0.10)))
                                )
                                .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(16)
        .nekoGlassCard()
    }
}
