import SwiftUI

// MARK: - System tab bar (iOS 26 Liquid Glass, iOS 17+ frosted fallback)

struct SystemGlassTabBar: View {
    @Binding var tab: PetTab
    var badge: Int = 0

    var body: some View {
        if #available(iOS 26.0, *) {
            nativeBar
        } else {
            legacyBar
        }
    }

    @available(iOS 26.0, *)
    private var nativeBar: some View {
        HStack(spacing: 4) {
            ForEach(PetTab.allCases) { item in
                Button {
                    guard tab != item else { return }
                    Haptics.soft()
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.82)) {
                        tab = item
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.icon)
                            .font(.system(size: 18, weight: .semibold))
                            .symbolEffect(.bounce, value: tab == item)
                        Text(item.title)
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(tab == item ? Color.white : Color.white.opacity(0.65))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background {
                        if tab == item {
                            Capsule(style: .continuous)
                                .fill(Color.white.opacity(0.14))
                                .overlay {
                                    Capsule(style: .continuous)
                                        .strokeBorder(.white.opacity(0.22), lineWidth: 0.6)
                                }
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if item == .care, badge > 0 {
                            Text("\(badge)")
                                .font(.system(size: 9, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(Capsule().fill(.red))
                                .padding(.trailing, 14)
                                .padding(.top, 4)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .glassEffect(.regular.interactive(), in: .capsule)
    }

    private var legacyBar: some View {
        HStack(spacing: 4) {
            ForEach(PetTab.allCases) { item in
                Button {
                    guard tab != item else { return }
                    Haptics.soft()
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.82)) {
                        tab = item
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.icon)
                            .font(.system(size: 18, weight: .semibold))
                        Text(item.title)
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(tab == item ? Color.white : Color.white.opacity(0.6))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background {
                        if tab == item {
                            Capsule(style: .continuous).fill(.white.opacity(0.13))
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .glassSurface(cornerRadius: 30, tint: .white.opacity(0.06))
    }
}

// MARK: - Pages

enum PetTab: Int, CaseIterable, Identifiable {
    case pet
    case care
    case stats
    case settings

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .pet: return "Верность"
        case .care: return "Уход"
        case .stats: return "Статистика"
        case .settings: return "Настройки"
        }
    }

    var icon: String {
        switch self {
        case .pet: return "heart.circle.fill"
        case .care: return "fork.knife"
        case .stats: return "chart.line.uptrend.xyaxis"
        case .settings: return "gearshape.fill"
        }
    }
}

struct PetRootView: View {
    @StateObject private var model = PetModel()
    @State private var tab: PetTab = .pet

    var body: some View {
        ZStack {
            GooGradientBackground()

            Group {
                switch tab {
                case .pet: PetHomeView(model: model)
                case .care: CareView(model: model)
                case .stats: StatsView(model: model)
                case .settings: SettingsView(model: model)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                SystemGlassTabBar(tab: $tab, badge: model.needsAttention ? 1 : 0)
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
                    .padding(.bottom, 4)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { model.startTicking() }
    }
}
