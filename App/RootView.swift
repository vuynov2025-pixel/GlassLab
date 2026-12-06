import SwiftUI

enum LabTab: Int, CaseIterable, Identifiable {
    case controls
    case effects
    case notify
    case hello
    case glass

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .controls: return "Стекло"
        case .effects: return "Эффекты"
        case .notify: return "Пуш"
        case .hello: return "Привет"
        case .glass: return "Лаборатория"
        }
    }

    var icon: String {
        switch self {
        case .controls: return "square.grid.2x2.fill"
        case .effects: return "sparkles"
        case .notify: return "bell.badge.fill"
        case .hello: return "pencil.tip.crop.circle.fill"
        case .glass: return "circle.hexagongrid.fill"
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
                        .padding(.horizontal, 10)
                        .padding(.top, 18)
                        .padding(.bottom, 2)
                }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var content: some View {
        switch tab {
        case .controls: ControlsScreen()
        case .effects: EffectsScreen()
        case .notify: NotifyScreen(notifier: notifier)
        case .hello: HelloScreen()
        case .glass: GlassLabScreen()
        }
    }
}

// MARK: - Tab bar

struct GlassTabBar: View {
    @Binding var selection: LabTab
    var badge: Int = 0

    @Namespace private var bubbleNS
    @State private var dragIndex: Int? = nil
    @State private var lensStretch: CGFloat = 0
    @State private var pressScale: CGFloat = 1
    @State private var wobble: CGFloat = 0

    private let barHeight: CGFloat = 78
    private let bubbleSize: CGFloat = 66

    var body: some View {
        GeometryReader { geo in
            let count = CGFloat(LabTab.allCases.count)
            let itemWidth = geo.size.width / count
            let selectedIndex = CGFloat(selection.rawValue)
            let centerX = itemWidth * (selectedIndex + 0.5)

            ZStack(alignment: .topLeading) {
                // Base capsule with frosted glass
                Capsule(style: .continuous)
                    .fill(.clear)
                    .glassSurface(cornerRadius: barHeight / 2)
                    .frame(height: barHeight)
                    .overlay {
                        Capsule(style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.05), .clear, .black.opacity(0.12)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    }
                    .overlay {
                        Capsule(style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.white.opacity(0.45), .white.opacity(0.06), .white.opacity(0.18)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
                    .overlay {
                        Capsule(style: .continuous)
                            .strokeBorder(.white.opacity(0.09), lineWidth: 0.7)
                            .blur(radius: 1.6)
                            .mask {
                                LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .center)
                            }
                    }

                // Icons & captions
                HStack(spacing: 0) {
                    ForEach(LabTab.allCases) { item in
                        let active = selection == item
                        VStack(spacing: 2) {
                            ZStack(alignment: .topTrailing) {
                                Image(systemName: item.icon)
                                    .font(.system(size: active ? 21 : 19, weight: .semibold))
                                    .foregroundStyle(active ? Color.white : Color.white.opacity(0.52))
                                    .frame(width: 44, height: 44)
                                    .shadow(color: active ? .white.opacity(0.4) : .clear, radius: 8)
                                if item == .notify, badge > 0 {
                                    Text("\(badge)")
                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 2)
                                        .background(Capsule().fill(Color(red: 0.93, green: 0.26, blue: 0.26)))
                                        .overlay(Capsule().strokeBorder(.white.opacity(0.3), lineWidth: 0.5))
                                        .offset(x: 8, y: -6)
                                }
                            }
                            Text(item.title)
                                .font(.system(size: 9.5, weight: active ? .bold : .medium))
                                .foregroundStyle(active ? Color.white : Color.white.opacity(0.45))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .frame(width: itemWidth)
                        .frame(maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            guard selection != item else {
                                Haptics.tap()
                                return
                            }
                            select(item)
                        }
                    }
                }
                .frame(height: barHeight)

                // Liquefied lens bubble
                lens
                    .frame(width: bubbleSize, height: bubbleSize)
                    .offset(
                        x: centerX - bubbleSize / 2 + CGFloat(selection.rawValue) * 0,
                        y: -12
                    )
                    .position(x: centerX, y: 20)
                    .allowsHitTesting(false)
            }
            .frame(height: barHeight)
            .contentShape(Capsule(style: .continuous))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let raw = Int(value.location.x / max(1, itemWidth))
                        let index = min(max(raw, 0), LabTab.allCases.count - 1)
                        dragIndex = index
                        let target = LabTab.allCases[index]
                        if target != selection {
                            Haptics.soft()
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.62, blendDuration: 0.1)) {
                                selection = target
                            }
                        }
                        let local = value.location.x - (itemWidth * (CGFloat(index) + 0.5))
                        lensStretch = max(-10, min(10, local * 0.25))
                    }
                    .onEnded { _ in
                        lensStretch = 0
                        dragIndex = nil
                        Haptics.rigid()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.45)) { wobble = 1 }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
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
                .glassSurface(cornerRadius: bubbleSize / 2, tint: .white.opacity(0.16), interactive: true)

            // Inner refraction shading
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.34), .white.opacity(0.04), .black.opacity(0.22)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Specular highlight
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [.white.opacity(0.85), .white.opacity(0.0)],
                        center: .center,
                        startRadius: 0,
                        endRadius: 26
                    )
                )
                .frame(width: 40, height: 26)
                .offset(x: -12, y: -16)
                .blur(radius: 1.5)

            // Rim light arc
            Circle()
                .trim(from: 0.02, to: 0.47)
                .stroke(
                    LinearGradient(
                        colors: [.white.opacity(0.9), .white.opacity(0.15)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: 1.6, lineCap: .round)
                )
                .padding(1.5)
                .rotationEffect(.degrees(-6))

            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.28), .clear, .white.opacity(0.12)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
        }
        .clipShape(Circle())
        .shadow(color: .black.opacity(0.45), radius: 14, x: 0, y: 8)
        .shadow(color: .cyan.opacity(0.28), radius: 22)
        .scaleEffect(x: 1 + lensStretch / 60 + wobble * 0.04, y: 1 - wobble * 0.05, anchor: .center)
        .matchedGeometryEffect(id: "lens", in: bubbleNS)
    }

    private func select(_ item: LabTab) {
        Haptics.soft()
        withAnimation(.spring(response: 0.42, dampingFraction: 0.6, blendDuration: 0.05)) {
            selection = item
        }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.4)) { pressScale = 1.08 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { pressScale = 1 }
        }
    }
}
