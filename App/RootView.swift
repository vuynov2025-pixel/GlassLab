import SwiftUI

enum LabTab: Int, CaseIterable, Identifiable {
    case controls
    case effects
    case notify
    case hello
    case glass
    case clicker

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .controls: return "Стекло"
        case .effects: return "Эффекты"
        case .notify: return "Пуш"
        case .hello: return "Привет"
        case .glass: return "Лаборатория"
        case .clicker: return "Кликер"
        }
    }

    var icon: String {
        switch self {
        case .controls: return "square.grid.2x2.fill"
        case .effects: return "sparkles"
        case .notify: return "bell.badge.fill"
        case .hello: return "pencil.tip.crop.circle.fill"
        case .glass: return "circle.hexagongrid.fill"
        case .clicker: return "hand.tap.fill"
        }
    }
}

struct RootView: View {
    @State private var tab: LabTab = .controls
    @State private var previousTab: LabTab = .controls
    @StateObject private var notifier = Notifier()

    var body: some View {
        ZStack {
            GooGradientBackground()

            GeometryReader { geo in
                ZStack {
                    screen(for: previousTab)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .offset(x: tab.rawValue > previousTab.rawValue ? -geo.size.width : geo.size.width)
                        .opacity(tab == previousTab ? 1 : 0.6)

                    screen(for: tab)
                        .frame(width: geo.size.width, height: geo.size.height)
                }
                .clipped()
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                GlassTabBar(selection: $tab, badge: notifier.pending.count, onSelect: { from, to in
                    previousTab = from
                    _ = to
                })
                .padding(.horizontal, 10)
                .padding(.top, 18)
                .padding(.bottom, 2)
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func screen(for tab: LabTab) -> some View {
        switch tab {
        case .controls: ControlsScreen()
        case .effects: EffectsScreen()
        case .notify: NotifyScreen(notifier: notifier)
        case .hello: HelloScreen()
        case .glass: GlassLabScreen()
        case .clicker: ClickerScreen()
        }
    }
}

// MARK: - Tab bar

struct GlassTabBar: View {
    @Binding var selection: LabTab
    var badge: Int = 0
    var onSelect: (LabTab, LabTab) -> Void = { _, _ in }

    @Namespace private var lensNS
    @State private var lensStretch: CGFloat = 0
    @State private var wobble: CGFloat = 0

    private let barHeight: CGFloat = 78
    private let bubbleSize: CGFloat = 62

    var body: some View {
        GeometryReader { geo in
            let count = CGFloat(LabTab.allCases.count)
            let itemWidth = geo.size.width / count
            let selectedIndex = CGFloat(selection.rawValue)
            let centerX = itemWidth * (selectedIndex + 0.5)

            ZStack(alignment: .topLeading) {
                Capsule(style: .continuous)
                    .fill(.clear)
                    .glassSurface(cornerRadius: barHeight / 2)
                    .frame(height: barHeight)
                    .overlay {
                        Capsule(style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.06), .clear, .black.opacity(0.14)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    }
                    .overlay {
                        Capsule(style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.white.opacity(0.4), .white.opacity(0.05), .white.opacity(0.16)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.8
                            )
                    }

                lens
                    .frame(width: bubbleSize, height: bubbleSize)
                    .position(x: centerX, y: 17)
                    .allowsHitTesting(false)
                    .zIndex(1)

                HStack(spacing: 0) {
                    ForEach(LabTab.allCases) { item in
                        let active = selection == item
                        VStack(spacing: 2) {
                            ZStack(alignment: .topTrailing) {
                                Image(systemName: item.icon)
                                    .font(.system(size: active ? 19 : 17, weight: .semibold))
                                    .foregroundStyle(active ? Color.white : Color.white.opacity(0.5))
                                    .frame(width: 40, height: 40)
                                if item == .notify, badge > 0 {
                                    Text("\(badge)")
                                        .font(.system(size: 9, weight: .bold, design: .rounded))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 4)
                                        .padding(.vertical, 1.5)
                                        .background(Capsule().fill(Color(red: 0.93, green: 0.26, blue: 0.26)))
                                        .offset(x: 6, y: -4)
                                }
                            }
                            Text(item.title)
                                .font(.system(size: 8.5, weight: active ? .bold : .medium))
                                .foregroundStyle(active ? Color.white : Color.white.opacity(0.42))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .frame(width: itemWidth)
                        .frame(maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            guard selection != item else {
                                Haptics.tap()
                                return
                            }
                            switchTo(item)
                        }
                    }
                }
                .frame(height: barHeight)
                .zIndex(2)
            }
            .frame(height: barHeight)
            .contentShape(Capsule(style: .continuous))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let raw = Int(value.location.x / max(1, itemWidth))
                        let index = min(max(raw, 0), LabTab.allCases.count - 1)
                        let target = LabTab.allCases[index]
                        if target != selection {
                            switchTo(target)
                        }
                        let local = value.location.x - (itemWidth * (CGFloat(index) + 0.5))
                        lensStretch = max(-8, min(8, local * 0.2))
                    }
                    .onEnded { _ in
                        lensStretch = 0
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.45)) { wobble = 1 }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { wobble = 0 }
                        }
                    }
            )
        }
        .frame(height: barHeight)
    }

    private var lens: some View {
        ZStack {
            Circle()
                .fill(.clear)
                .glassSurface(cornerRadius: bubbleSize / 2, tint: .white.opacity(0.14), interactive: true)

            Circle()
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.28), .white.opacity(0.02), .black.opacity(0.18)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [.white.opacity(0.8), .white.opacity(0.0)],
                        center: .center,
                        startRadius: 0,
                        endRadius: 22
                    )
                )
                .frame(width: 34, height: 22)
                .offset(x: -10, y: -14)
                .blur(radius: 1.2)

            Circle()
                .trim(from: 0.04, to: 0.46)
                .stroke(
                    LinearGradient(
                        colors: [.white.opacity(0.85), .white.opacity(0.12)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: 1.4, lineCap: .round)
                )
                .padding(1)
        }
        .clipShape(Circle())
        .shadow(color: .black.opacity(0.4), radius: 12, x: 0, y: 7)
        .shadow(color: .cyan.opacity(0.22), radius: 18)
        .scaleEffect(x: 1 + lensStretch / 70 + wobble * 0.03, y: 1 - wobble * 0.04, anchor: .center)
        .matchedGeometryEffect(id: "lens", in: lensNS)
    }

    private func switchTo(_ item: LabTab) {
        let from = selection
        Haptics.soft()
        withAnimation(.spring(response: 0.5, dampingFraction: 0.86, blendDuration: 0.1)) {
            selection = item
        }
        onSelect(from, item)
    }
}
