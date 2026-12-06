import SwiftUI

// MARK: - Clicker

struct ClickerScreen: View {
    @AppStorage("glasslab.clicks") private var storedClicks: Int = 0
    @State private var clicks: Int = 0
    @State private var ripples: [Ripple] = []
    @State private var pop: CGFloat = 1
    @State private var glow: Double = 0.25
    @State private var haze: Double = 0.3
    @State private var hue: Double = 0.55
    @State private var combo: Int = 0
    @State private var lastTap: Date = .distantPast
    @State private var milestone: String?
    @State private var showReset = false
    @State private var pulse = false

    private struct Ripple: Identifiable {
        let id = UUID()
        var position: CGPoint
        var scale: CGFloat
        var opacity: Double
        var colorIndex: Int
    }

    private let levelNames = ["Росинка", "Капля", "Лужица", "Ручей", "Поток", "Океан", "Море", "Атлантика"]

    private var level: Int {
        let thresholds = [0, 10, 25, 60, 120, 250, 500, 1000]
        var result = 0
        for (index, value) in thresholds.enumerated() where clicks >= value {
            result = index
        }
        return min(result, levelNames.count - 1)
    }

    private var progress: CGFloat {
        let thresholds = [0, 10, 25, 60, 120, 250, 500, 1000]
        guard level < thresholds.count - 1 else { return 1 }
        let from = CGFloat(thresholds[level])
        let to = CGFloat(thresholds[level + 1])
        return (CGFloat(clicks) - from) / max(1, to - from)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ScreenHeader(title: "Кликер", subtitle: "Всё из жидкого стекла")

                // Stat pill row
                HStack(spacing: 10) {
                    statPill(title: "Клики", value: "\(clicks)", icon: "hand.tap.fill", tint: .cyan)
                    statPill(title: "Комбо", value: "×\(combo)", icon: "flame.fill", tint: .orange)
                    statPill(title: "Рекорд", value: "\(storedClicks)", icon: "crown.fill", tint: .yellow)
                }

                // Main glass orb
                GeometryReader { geo in
                    ZStack {
                        RoundedRectangle(cornerRadius: 34, style: .continuous)
                            .fill(.black.opacity(0.3))
                            .overlay {
                                // Glass haze behind the orb
                                RadialGradient(
                                    colors: [
                                        Color(hue: hue, saturation: 0.65, brightness: 0.9).opacity(haze),
                                        .clear
                                    ],
                                    center: .center,
                                    startRadius: 4,
                                    endRadius: 200
                                )
                                .blur(radius: 12)
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))

                        ForEach(ripples) { ripple in
                            Circle()
                                .strokeBorder(
                                    Color(hue: hue, saturation: 0.7, brightness: 1).opacity(ripple.opacity),
                                    lineWidth: 2
                                )
                                .frame(width: 120 * ripple.scale, height: 120 * ripple.scale)
                                .position(ripple.position)
                        }

                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [
                                            Color(hue: hue, saturation: 0.55, brightness: 1).opacity(0.9),
                                            Color(hue: hue + 0.08, saturation: 0.7, brightness: 0.75).opacity(0.75),
                                            Color.black.opacity(0.15)
                                        ],
                                        center: .init(x: 0.35, y: 0.3),
                                        startRadius: 4,
                                        endRadius: 160
                                    )
                                )

                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.white.opacity(0.45), .clear],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )

                            Ellipse()
                                .fill(
                                    RadialGradient(
                                        colors: [.white.opacity(0.85), .white.opacity(0)],
                                        center: .center,
                                        startRadius: 0,
                                        endRadius: 30
                                    )
                                )
                                .frame(width: 46, height: 30)
                                .offset(x: -26, y: -34)
                                .blur(radius: 1.4)

                            Circle()
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [.white.opacity(0.75), .white.opacity(0.1), .white.opacity(0.35)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1.2
                                )

                            VStack(spacing: -2) {
                                Text("\(clicks)")
                                    .font(.system(size: 46, weight: .heavy, design: .rounded))
                                    .foregroundStyle(.white)
                                    .shadow(color: .black.opacity(0.35), radius: 8, y: 2)
                                    .contentTransition(.numericText())
                                Text(levelNames[level].uppercased())
                                    .font(.system(size: 10, weight: .bold))
                                    .kerning(1.6)
                                    .foregroundStyle(.white.opacity(0.85))
                            }
                        }
                        .frame(width: 210, height: 210)
                        .shadow(color: Color(hue: hue, saturation: 0.7, brightness: 0.8).opacity(glow + 0.25), radius: 34)
                        .shadow(color: .black.opacity(0.4), radius: 18, x: 0, y: 14)
                        .scaleEffect(pop * (pulse ? 1.015 : 0.995))
                        .contentShape(Circle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onEnded { value in
                                    tap(at: value.location, in: geo.size)
                                }
                        )
                    }
                }
                .frame(height: 300)

                // Progress toward next level
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Уровень: \(levelNames[level])")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.85))
                        Spacer()
                        Text(level < levelNames.count - 1 ? "до «\(levelNames[level + 1])»" : "максимум")
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.45))
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(.white.opacity(0.1))
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(hue: hue, saturation: 0.6, brightness: 1),
                                            .white.opacity(0.9)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(10, geo.size.width * progress))
                                .shadow(color: Color(hue: hue, saturation: 0.7, brightness: 1).opacity(0.7), radius: 8)
                        }
                    }
                    .frame(height: 10)
                }
                .padding(16)
                .glassSurface(cornerRadius: 24, tint: .white.opacity(0.08))

                // Glass colour & light controls
                GlassCard(title: "Стекло", subtitle: "Цвет, свечение и дымка") {
                    VStack(spacing: 12) {
                        sliderRow("Оттенок", value: $hue, colors: [.cyan, .purple], icon: "paintpalette.fill")
                        sliderRow("Свечение", value: $glow, colors: [.mint, .green], icon: "light.max")
                        sliderRow("Дымка", value: $haze, colors: [.white, .gray], icon: "cloud.fog.fill")
                    }
                }

                // Glass buttons
                HStack(spacing: 10) {
                    glassAction("Отдалить", icon: "minus.circle.fill", tint: .red) {
                        guard clicks > 0 else { return }
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            clicks -= 1
                        }
                        Haptics.warning()
                    }
                    glassAction("Сброс", icon: "arrow.counterclockwise", tint: .orange) {
                        showReset = true
                    }
                }

                // Achievement hints
                GlassCard(title: "Вехи", subtitle: "Достижения кликера") {
                    VStack(spacing: 8) {
                        ForEach(0..<levelNames.count, id: \.self) { index in
                            let unlocked = level >= index
                            HStack(spacing: 10) {
                                Image(systemName: unlocked ? "checkmark.seal.fill" : "seal")
                                    .font(.system(size: 14))
                                    .foregroundStyle(unlocked ? .mint : .white.opacity(0.28))
                                Text(levelNames[index])
                                    .font(.system(size: 13, weight: unlocked ? .semibold : .regular))
                                    .foregroundStyle(.white.opacity(unlocked ? 0.9 : 0.45))
                                Spacer()
                                Text("\([0, 10, 25, 60, 120, 250, 500, 1000][index])")
                                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.35))
                            }
                        }
                    }
                }
                .padding(.bottom, 8)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)
        }
        .onAppear {
            clicks = storedClicks
            withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
        .alert("Сбросить прогресс?", isPresented: $showReset) {
            Button("Отмена", role: .cancel) {}
            Button("Сбросить", role: .destructive) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    clicks = 0
                    combo = 0
                }
                storedClicks = 0
                Haptics.success()
            }
        } message: {
            Text("Рекорд \(storedClicks) будет сохранён.")
        }
        .overlay(alignment: .top) {
            if let milestone {
                Text(milestone)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(.white))
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private func tap(at point: CGPoint, in size: CGSize) {
        clicks += 1
        if clicks > storedClicks { storedClicks = clicks }

        let now = Date()
        combo = now.timeIntervalSince(lastTap) < 1.2 ? combo + 1 : 1
        lastTap = now

        Haptics.tap()
        withAnimation(.spring(response: 0.22, dampingFraction: 0.45)) { pop = 0.93 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.09) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) { pop = 1 }
        }

        let ripple = Ripple(position: point, scale: 0.4, opacity: 0.9, colorIndex: 0)
        ripples.append(ripple)
        withAnimation(.easeOut(duration: 0.65)) {
            if let index = ripples.firstIndex(where: { $0.id == ripple.id }) {
                ripples[index].scale = 2.4
                ripples[index].opacity = 0
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            ripples.removeAll { $0.id == ripple.id }
        }

        if [10, 25, 60, 120, 250, 500, 1000].contains(clicks) {
            Haptics.success()
            milestone = "Новый уровень: \(levelNames[level])"
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                withAnimation(.easeInOut(duration: 0.35)) { milestone = nil }
            }
        }
        _ = size
    }

    private func statPill(title: String, value: String, icon: String, tint: Color) -> some View {
        VStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundStyle(tint)
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .contentTransition(.numericText())
            Text(title)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .glassSurface(cornerRadius: 20, tint: tint.opacity(0.14))
    }

    private func sliderRow(_ title: String, value: Binding<Double>, colors: [Color], icon: String) -> some View {
        VStack(spacing: 6) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.6))
                Text(title)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
                Text("\(Int(value.wrappedValue * 100))%")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .contentTransition(.numericText())
            }
            Slider(value: value, in: 0...1)
                .tint(colors[0])
        }
    }

    private func glassAction(_ title: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            HStack(spacing: 7) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(.white.opacity(0.9))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .glassSurface(cornerRadius: 18, tint: tint.opacity(0.22), interactive: true)
        }
        .buttonStyle(.plain)
    }
}
