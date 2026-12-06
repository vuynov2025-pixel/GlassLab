import SwiftUI

struct HelloScreen: View {
    @State private var showAnimation = false
    @State private var palette: HandPalette = .sunset
    @State private var shuffle = false

    private let words = HandWords.all

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                ScreenHeader(title: "Привет", subtitle: "Слово пишется ручкой из жидкого стекла")

                VStack(spacing: 0) {
                    ZStack {
                        Color.black

                        if let first = words.first {
                            HandWritingView(
                                word: first,
                                progress: 1,
                                palette: palette,
                                showPen: false
                            )
                            .padding(.horizontal, 12)
                        } else {
                            Text("Загрузка контуров…")
                                .font(.system(size: 13))
                                .foregroundStyle(.white.opacity(0.5))
                        }
                    }
                    .frame(height: 190)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(.white.opacity(0.08), lineWidth: 1)
                    }

                    GlassButton(title: "Смотреть анимацию", systemImage: "play.fill", tint: .white) {
                        showAnimation = true
                    }
                    .padding(.top, 14)
                }
                .padding(16)
                .glassSurface(cornerRadius: 30)

                GlassCard(title: "Цвет линии", subtitle: palette.name) {
                    HStack(spacing: 10) {
                        ForEach(HandPalette.allCases) { item in
                            Button {
                                Haptics.soft()
                                withAnimation(.snappy) { palette = item }
                            } label: {
                                ZStack {
                                    Capsule()
                                        .fill(item.gradient)
                                        .frame(height: 40)
                                    if palette == item {
                                        Capsule()
                                            .strokeBorder(.white, lineWidth: 2)
                                            .frame(height: 40)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Text(palette.name)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.55))
                }

                GlassCard(title: "Как это работает", subtitle: "Техroller: векторный контур → маска → свечение") {
                    VStack(alignment: .leading, spacing: 8) {
                        step("1", "Буквы — реальные векторные контуры рукописного шрифта")
                        step("2", "Заливка закатным градиентом и полупрозрачным стеклом")
                        step("3", "Линия открывается маской слева направо, как перо")
                        step("4", "Свечение и «мокрая» капля на конце строки")
                    }
                }

                GlassCard(title: "Слова", subtitle: "13 рукописных слов на языках мира") {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(words) { item in
                            HStack(spacing: 6) {
                                Text(item.word)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white.opacity(0.9))
                                Spacer()
                                Text(item.language)
                                    .font(.system(size: 9, weight: .medium))
                                    .foregroundStyle(.white.opacity(0.4))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(.white.opacity(0.06))
                            }
                        }
                    }
                }
                .padding(.bottom, 8)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)
        }
        .fullScreenCover(isPresented: $showAnimation) {
            HelloAnimationView(initialPalette: palette)
        }
    }

    private func step(_ number: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(number)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.black)
                .frame(width: 18, height: 18)
                .background(Circle().fill(.white.opacity(0.85)))
            Text(text)
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.72))
        }
    }
}

struct HelloAnimationView: View {
    let initialPalette: HandPalette

    @Environment(\.dismiss) private var dismiss
    @State private var index = 0
    @State private var progress: Double = 0
    @State private var opacity: Double = 1
    @State private var palette: HandPalette = .sunset
    @State private var phase: Double = 0
    @State private var loop = true

    private let words = HandWords.all

    private var current: HandWordModel {
        words[index % max(words.count, 1)]
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            RadialGradient(
                colors: [palette.colors[min(2, palette.colors.count - 1)].opacity(0.18), .clear],
                center: .center,
                startRadius: 10,
                endRadius: 420
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                Spacer(minLength: 30)

                if words.isEmpty {
                    Text("Не удалось загрузить контуры")
                        .foregroundStyle(.white.opacity(0.6))
                } else {
                    HandWritingView(
                        word: current,
                        progress: progress,
                        palette: palette
                    )
                    .frame(height: 190)
                    .opacity(opacity)
                    .padding(.horizontal, 12)

                    Text(current.language)
                        .font(.system(size: 11, weight: .semibold))
                        .kerning(3)
                        .foregroundStyle(.white.opacity(0.35))
                        .opacity(opacity)
                }

                Spacer()

                HStack(spacing: 7) {
                    ForEach(words.indices, id: \.self) { item in
                        let active = item == index % words.count
                        Circle()
                            .fill(active ? Color.white : Color.white.opacity(0.18))
                            .frame(width: active ? 7 : 5, height: active ? 7 : 5)
                    }
                }
                .animation(.snappy, value: index)

                HStack(spacing: 10) {
                    ForEach(HandPalette.allCases) { item in
                        Button {
                            Haptics.soft()
                            withAnimation(.snappy) { palette = item }
                        } label: {
                            Circle()
                                .fill(item.gradient)
                                .frame(width: palette == item ? 26 : 18, height: palette == item ? 26 : 18)
                                .overlay {
                                    Circle().strokeBorder(.white.opacity(palette == item ? 0.9 : 0.15), lineWidth: 1)
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }

                HStack(spacing: 18) {
                    Button {
                        Haptics.tap()
                        step(-1)
                    } label: {
                        Image(systemName: "backward.fill")
                            .font(.system(size: 15))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    .buttonStyle(.plain)

                    Button {
                        Haptics.tap()
                        loop.toggle()
                    } label: {
                        Image(systemName: loop ? "pause.fill" : "play.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(.white)
                            .frame(width: 54, height: 54)
                            .glassSurface(cornerRadius: 27, tint: .white.opacity(0.12), interactive: true)
                    }
                    .buttonStyle(.plain)

                    Button {
                        Haptics.tap()
                        step(1)
                    } label: {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 15))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    .buttonStyle(.plain)

                    Button {
                        Haptics.tap()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white.opacity(0.7))
                            .frame(width: 40, height: 40)
                            .glassSurface(cornerRadius: 20, tint: .white.opacity(0.1))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 26)
            }
        }
        .preferredColorScheme(.dark)
        .task { await runLoop() }
    }

    private func step(_ delta: Int) {
        let count = max(words.count, 1)
        index = (index + delta + count) % count
        progress = 1
        opacity = 1
    }

    @MainActor
    private func runLoop() async {
        while !Task.isCancelled {
            let word = current
            progress = 0
            withAnimation(.easeOut(duration: 0.2)) { opacity = 1 }

            let duration = 0.9 + Double(max(word.word.count, 3)) * 0.12
            withAnimation(.linear(duration: duration)) { progress = 1 }
            let steps = max(word.word.count, 1)
            let step = UInt64(duration * 1_000_000_000) / UInt64(steps)
            for _ in 0..<steps {
                if Task.isCancelled { return }
                Haptics.soft()
                try? await Task.sleep(nanoseconds: step)
            }

            try? await Task.sleep(nanoseconds: 1_500_000_000)
            if Task.isCancelled { return }

            withAnimation(.easeIn(duration: 0.45)) { opacity = 0 }
            try? await Task.sleep(nanoseconds: 560_000_000)
            if Task.isCancelled { return }

            if loop {
                index += 1
            }
            if words.isEmpty { break }
        }
    }
}
