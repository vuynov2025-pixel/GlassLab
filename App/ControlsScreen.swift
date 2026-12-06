import SwiftUI

struct ControlsScreen: View {
    @State private var glow = true
    @State private var haptics = true
    @State private var blur = false
    @State private var level: Double = 0.62
    @State private var glassSlider: Double = 0.35
    @State private var segment = 1
    @State private var steps = 3
    @State private var progress: Double = 0.45
    @State private var taps = 0
    @State private var pressed = false
    @State private var showHello = false

    private let segments = ["Лёд", "Стекло", "Пар"]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ScreenHeader(title: "Liquid Glass", subtitle: "Компоненты нового стеклянного интерфейса")

                GlassCard(title: "Кнопки", subtitle: "Обычные, акцентные и иконки", tint: .cyan.opacity(0.18)) {
                    VStack(spacing: 10) {
                        GlassButton(title: "Стеклянная кнопка", systemImage: "cube.transparent") {
                            taps += 1
                        }
                        HStack(spacing: 10) {
                            GlassButton(title: "Акцент", systemImage: "bolt.fill", tint: .cyan) { taps += 1 }
                            GlassButton(title: "Тёплый", systemImage: "flame.fill", tint: .orange) { taps += 1 }
                        }
                        HStack(spacing: 10) {
                            GlassIconButton(systemImage: "heart.fill", tint: .pink) { taps += 1 }
                            GlassIconButton(systemImage: "star.fill", tint: .yellow) { taps += 1 }
                            GlassIconButton(systemImage: "bolt.heart.fill", tint: .mint) { taps += 1 }
                            GlassIconButton(systemImage: "trash.fill", tint: .red) { taps += 1 }
                        }
                        Text("Нажатий: \(taps)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white.opacity(0.6))
                            .frame(maxWidth: .infinity, alignment: .center)
                            .contentTransition(.numericText())
                    }
                }

                GlassCard(title: "Переключатели", subtitle: "Toggle с разными акцентами") {
                    VStack(spacing: 12) {
                        row("Подсветка стекла", isOn: $glow, tint: .cyan)
                        row("Тактильный отклик", isOn: $haptics, tint: .mint)
                        row("Размытие фона", isOn: $blur, tint: .purple)
                    }
                }

                GlassCard(title: "Слайдеры", subtitle: "Системный и стеклянный") {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack {
                            Text("Прозрачность")
                                .font(.system(size: 13))
                                .foregroundStyle(.white.opacity(0.8))
                            Spacer()
                            Text("\(Int(level * 100))%")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(.cyan)
                                .contentTransition(.numericText())
                        }
                        Slider(value: $level, in: 0...1)
                            .tint(.cyan)

                        LiquidSlider(value: $glassSlider, tint: .mint)
                            .frame(height: 34)
                        Text("Стеклянный ползунок: \(Int(glassSlider * 100))%")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.55))
                    }
                }

                GlassCard(title: "Сегменты", subtitle: "Переключатель и степпер") {
                    VStack(alignment: .leading, spacing: 14) {
                        Picker("Режим", selection: $segment) {
                            ForEach(segments.indices, id: \.self) { index in
                                Text(segments[index]).tag(index)
                            }
                        }
                        .pickerStyle(.segmented)

                        HStack {
                            Text("Уровень: \(steps)")
                                .font(.system(size: 13))
                                .foregroundStyle(.white.opacity(0.8))
                            Spacer()
                            Stepper("", value: $steps, in: 0...10)
                                .labelsHidden()
                        }
                    }
                }

                GlassCard(title: "Прогресс", subtitle: "Полоса с градиентом") {
                    VStack(alignment: .leading, spacing: 12) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(.white.opacity(0.12))
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [.cyan, .mint, .purple],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: max(8, geo.size.width * progress))
                                    .shadow(color: .cyan.opacity(0.6), radius: 8)
                            }
                        }
                        .frame(height: 12)

                        Button {
                            Haptics.soft()
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                                progress = progress >= 1 ? 0.1 : min(1, progress + 0.18)
                            }
                        } label: {
                            Text("Добавить прогресс")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.85))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .glassSurface(cornerRadius: 16, tint: .purple.opacity(0.25), interactive: true)
                        }
                        .buttonStyle(.plain)
                    }
                }

                GlassCard(title: "Живое стекло", subtitle: "Нажмите и удерживайте плашку") {
                    Text("Я реагирую на нажатие и тянусь за пальцем")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 26)
                        .glassSurface(
                            cornerRadius: pressed ? 34 : 22,
                            tint: pressed ? .cyan.opacity(0.4) : .white.opacity(0.12),
                            interactive: true
                        )
                        .scaleEffect(pressed ? 1.03 : 1)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { _ in
                                    if !pressed {
                                        Haptics.rigid()
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                            pressed = true
                                        }
                                    }
                                }
                                .onEnded { _ in
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                        pressed = false
                                    }
                                }
                        )
                }

                GlassButton(title: "Открыть анимацию «Привет»", systemImage: "wand.and.stars", tint: .mint) {
                    showHello = true
                }
                .padding(.bottom, 8)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .fullScreenCover(isPresented: $showHello) {
            HelloAnimationView(initialPalette: .sunset)
        }
    }

    private func row(_ title: String, isOn: Binding<Bool>, tint: Color) -> some View {
        Toggle(isOn: isOn) {
            Text(title)
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.85))
        }
        .tint(tint)
    }
}

struct LiquidSlider: View {
    @Binding var value: Double
    var tint: Color = .cyan
    @State private var dragging = false

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let knob: CGFloat = 30
            let x = CGFloat(value) * (width - knob)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.white.opacity(0.12))
                    .overlay {
                        Capsule()
                            .strokeBorder(.white.opacity(0.18), lineWidth: 1)
                    }

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [tint.opacity(0.9), tint.opacity(0.35)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: x + knob / 2)

                Circle()
                    .fill(.ultraThinMaterial)
                    .overlay {
                        Circle()
                            .strokeBorder(.white.opacity(0.7), lineWidth: 1)
                    }
                    .frame(width: knob, height: knob)
                    .shadow(color: .black.opacity(0.35), radius: 6, y: 3)
                    .offset(x: x)
                    .scaleEffect(dragging ? 1.15 : 1)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        dragging = true
                        let raw = (gesture.location.x - knob / 2) / max(1, width - knob)
                        value = min(max(Double(raw), 0), 1)
                    }
                    .onEnded { _ in
                        dragging = false
                        Haptics.soft()
                    }
            )
        }
    }
}
