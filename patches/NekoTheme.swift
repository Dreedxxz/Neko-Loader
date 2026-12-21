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
