import SwiftUI

enum LabTab: Int, CaseIterable, Identifiable {
    case controls
    case effects
    case notify
    case hello

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .controls: return "Стекло"
        case .effects: return "Эффекты"
        case .notify: return "Пуш"
        case .hello: return "Привет"
        }
    }

    var icon: String {
        switch self {
        case .controls: return "square.grid.2x2.fill"
        case .effects: return "sparkles"
        case .notify: return "bell.badge.fill"
        case .hello: return "hand.wave.fill"
        }
    }
}

struct RootView: View {
    @State private var tab: LabTab = .controls

    var body: some View {
        ZStack {
            AuroraBackground()

            content
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    GlassTabBar(selection: $tab)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 6)
                        .padding(.top, 4)
                }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var content: some View {
        switch tab {
        case .controls:
            ControlsScreen()
                .transition(.opacity)
        case .effects:
            EffectsScreen()
                .transition(.opacity)
        case .notify:
            NotifyScreen()
                .transition(.opacity)
        case .hello:
            HelloScreen()
                .transition(.opacity)
        }
    }
}

struct GlassTabBar: View {
    @Binding var selection: LabTab
    @Namespace private var pill

    var body: some View {
        GeometryReader { geo in
            let count = CGFloat(LabTab.allCases.count)
            let itemWidth = (geo.size.width - 12) / count

            HStack(spacing: 0) {
                ForEach(LabTab.allCases) { item in
                    Button {
                        guard selection != item else { return }
                        Haptics.soft()
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                            selection = item
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: item.icon)
                                .font(.system(size: 17, weight: .semibold))
                            Text(item.title)
                                .font(.system(size: 10, weight: .semibold))
                        }
                        .foregroundStyle(selection == item ? Color.white : Color.white.opacity(0.5))
                        .frame(width: itemWidth, height: 48)
                        .background {
                            if selection == item {
                                RoundedRectangle(cornerRadius: 17, style: .continuous)
                                    .fill(.white.opacity(0.17))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 17, style: .continuous)
                                            .strokeBorder(.white.opacity(0.28), lineWidth: 1)
                                    }
                                    .matchedGeometryEffect(id: "tab-pill", in: pill)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(6)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let index = Int((value.location.x - 6) / itemWidth)
                        let clamped = min(max(index, 0), LabTab.allCases.count - 1)
                        let target = LabTab.allCases[clamped]
                        guard target != selection else { return }
                        Haptics.soft()
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                            selection = target
                        }
                    }
            )
        }
        .frame(height: 60)
        .glassSurface(cornerRadius: 28, tint: .cyan.opacity(0.12))
    }
}
