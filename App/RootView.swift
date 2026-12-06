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
    @StateObject private var notifier = Notifier()

    var body: some View {
        ZStack {
            AuroraBackground()

            content
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    GlassTabBar(selection: $tab, badge: notifier.pending.count)
                        .padding(.horizontal, 12)
                        .padding(.top, 12)
                        .padding(.bottom, 2)
                }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var content: some View {
        switch tab {
        case .controls:
            ControlsScreen()
        case .effects:
            EffectsScreen()
        case .notify:
            NotifyScreen(notifier: notifier)
        case .hello:
            HelloScreen()
        }
    }
}

struct GlassTabBar: View {
    @Binding var selection: LabTab
    var badge: Int = 0

    @Namespace private var blob
    @State private var squash: CGFloat = 1

    private let barHeight: CGFloat = 74
    private let bubble: CGFloat = 58

    var body: some View {
        GeometryReader { geo in
            let count = CGFloat(LabTab.allCases.count)
            let itemWidth = geo.size.width / count

            ZStack(alignment: .top) {
                Capsule(style: .continuous)
                    .fill(.clear)
                    .glassSurface(cornerRadius: barHeight / 2)
                    .frame(height: barHeight)

                HStack(spacing: 0) {
                    ForEach(LabTab.allCases) { item in
                        itemView(item, width: itemWidth)
                    }
                }
                .frame(height: barHeight)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let raw = Int(value.location.x / max(1, itemWidth))
                            let index = min(max(raw, 0), LabTab.allCases.count - 1)
                            let target = LabTab.allCases[index]
                            guard target != selection else { return }
                            Haptics.soft()
                            withAnimation(.spring(response: 0.42, dampingFraction: 0.68)) {
                                selection = target
                            }
                        }
                )
            }
            .frame(height: barHeight)
        }
        .frame(height: barHeight)
    }

    private func itemView(_ item: LabTab, width: CGFloat) -> some View {
        let active = selection == item

        return VStack(spacing: 1) {
            ZStack {
                if active {
                    Circle()
                        .fill(.clear)
                        .frame(width: bubble, height: bubble)
                        .glassSurface(cornerRadius: bubble / 2, tint: .white.opacity(0.14), interactive: true)
                        .overlay {
                            Circle()
                                .strokeBorder(.white.opacity(0.16), lineWidth: 1)
                        }
                        .shadow(color: .black.opacity(0.45), radius: 12, y: 6)
                        .matchedGeometryEffect(id: "tab-blob", in: blob)
                        .scaleEffect(x: 1, y: squash, anchor: .center)
                }

                Image(systemName: item.icon)
                    .font(.system(size: active ? 21 : 19, weight: .semibold))
                    .foregroundStyle(active ? Color.white : Color.white.opacity(0.55))
                    .frame(width: 44, height: 44)

                if item == .notify, badge > 0 {
                    Text("\(badge)")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background {
                            Capsule().fill(Color(red: 0.93, green: 0.26, blue: 0.26))
                        }
                        .overlay {
                            Capsule().strokeBorder(.white.opacity(0.25), lineWidth: 0.5)
                        }
                        .offset(x: 14, y: -14)
                }
            }
            .frame(width: bubble, height: bubble)
            .offset(y: -9)

            Text(item.title)
                .font(.system(size: 9.5, weight: active ? .bold : .medium))
                .foregroundStyle(active ? Color.white : Color.white.opacity(0.5))
                .offset(y: -4)
        }
        .frame(width: width)
        .frame(maxHeight: .infinity, alignment: .center)
        .onTapGesture {
            guard selection != item else { return }
            Haptics.soft()
            withAnimation(.spring(response: 0.42, dampingFraction: 0.68)) {
                selection = item
            }
            withAnimation(.spring(response: 0.28, dampingFraction: 0.45)) {
                squash = 1.14
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    squash = 1
                }
            }
        }
    }
}
