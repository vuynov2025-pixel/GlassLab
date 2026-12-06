import SwiftUI

extension Character {
    var isCyrillicScript: Bool {
        guard let scalar = unicodeScalars.first else { return false }
        return (0x0400...0x04FF).contains(scalar.value)
    }

    var isFarEastScript: Bool {
        guard let scalar = unicodeScalars.first else { return false }
        return scalar.value > 0x2E80
    }
}

struct HelloScreen: View {
    @State private var showAnimation = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ScreenHeader(title: "Привет", subtitle: "Письмо от руки, как на экране после обновления")

                GlassCard(title: "Анимация", subtitle: "Слово пишется по буквам на чёрном фоне", tint: .white.opacity(0.12)) {
                    VStack(spacing: 14) {
                        ZStack {
                            Color.black
                                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))

                            Text("Привет")
                                .font(.custom("Georgia-BoldItalic", size: 52))
                                .foregroundStyle(.white)
                                .shadow(color: .white.opacity(0.3), radius: 16)
                        }
                        .frame(height: 170)

                        Text("16 языков подряд: слово прорисовывается слева направо, будто его пишут ручкой, затем плавно растворяется и начинается следующее.")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.55))
                            .multilineTextAlignment(.center)
                    }
                }

                GlassButton(title: "Открыть анимацию", systemImage: "play.fill", tint: .white) {
                    showAnimation = true
                }

                GlassCard(title: "Языки", subtitle: "Что будет написано") {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(HelloAnimationView.phrases, id: \.word) { item in
                            HStack(spacing: 6) {
                                Text(item.word)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white.opacity(0.9))
                                Spacer()
                                Text(item.lang)
                                    .font(.system(size: 10, weight: .medium))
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
            .padding(.bottom, 12)
        }
        .fullScreenCover(isPresented: $showAnimation) {
            HelloAnimationView()
        }
    }
}

struct WritingWord: View {
    let word: String
    let font: Font
    let progress: Double

    var body: some View {
        Text(word)
            .font(font)
            .foregroundStyle(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.3)
            .shadow(color: .white.opacity(0.22), radius: 20)
            .mask {
                GeometryReader { geo in
                    let edge = CGFloat(min(max(progress, 0), 1))
                    LinearGradient(
                        stops: [
                            .init(color: .white, location: 0),
                            .init(color: .white, location: max(0, edge - 0.05)),
                            .init(color: .clear, location: min(1, edge))
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geo.size.width, height: geo.size.height)
                }
            }
            .overlay {
                GeometryReader { geo in
                    Circle()
                        .fill(.white)
                        .frame(width: 8, height: 8)
                        .shadow(color: .white.opacity(0.9), radius: 10)
                        .position(
                            x: CGFloat(min(max(progress, 0), 1)) * geo.size.width,
                            y: geo.size.height * 0.62
                        )
                        .opacity(progress > 0.02 && progress < 0.99 ? 1 : 0)
                }
            }
    }
}

struct HelloAnimationView: View {
    struct Phrase: Hashable {
        let word: String
        let lang: String
    }

    static let phrases: [Phrase] = [
        Phrase(word: "Привет", lang: "РУССКИЙ"),
        Phrase(word: "Hello", lang: "ENGLISH"),
        Phrase(word: "Hola", lang: "ESPAÑOL"),
        Phrase(word: "Bonjour", lang: "FRANÇAIS"),
        Phrase(word: "Ciao", lang: "ITALIANO"),
        Phrase(word: "Hallo", lang: "DEUTSCH"),
        Phrase(word: "Olá", lang: "PORTUGUÊS"),
        Phrase(word: "こんにちは", lang: "日本語"),
        Phrase(word: "안녕하세요", lang: "한국어"),
        Phrase(word: "你好", lang: "中文"),
        Phrase(word: "Merhaba", lang: "TÜRKÇE"),
        Phrase(word: "Ahoj", lang: "ČEŠTINA"),
        Phrase(word: "Γειά σου", lang: "ΕΛΛΗΝΙΚΑ"),
        Phrase(word: "Сәлем", lang: "ҚАЗАҚША"),
        Phrase(word: "नमस्ते", lang: "हिन्दी"),
        Phrase(word: "Hej", lang: "SVENSKA")
    ]

    @Environment(\.dismiss) private var dismiss
    @State private var index = 0
    @State private var progress: Double = 0
    @State private var opacity: Double = 1

    private var current: Phrase { Self.phrases[index % Self.phrases.count] }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            RadialGradient(
                colors: [.white.opacity(0.09), .clear],
                center: .center,
                startRadius: 4,
                endRadius: 330
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer(minLength: 20)

                WritingWord(word: current.word, font: font(for: current.word), progress: progress)
                    .opacity(opacity)
                    .padding(.horizontal, 22)

                Text(current.lang)
                    .font(.system(size: 11, weight: .semibold))
                    .kerning(3)
                    .foregroundStyle(.white.opacity(0.32))
                    .opacity(opacity)

                Spacer()

                HStack(spacing: 7) {
                    ForEach(Self.phrases.indices, id: \.self) { item in
                        let active = item == index % Self.phrases.count
                        Circle()
                            .fill(active ? Color.white : Color.white.opacity(0.18))
                            .frame(width: active ? 7 : 5, height: active ? 7 : 5)
                    }
                }
                .animation(.snappy, value: index)

                Button {
                    Haptics.tap()
                    dismiss()
                } label: {
                    Text("Закрыть")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.75))
                        .padding(.horizontal, 26)
                        .padding(.vertical, 12)
                        .background {
                            Capsule().strokeBorder(.white.opacity(0.22), lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
                .padding(.bottom, 26)
            }
        }
        .preferredColorScheme(.dark)
        .task { await runLoop() }
    }

    private func font(for word: String) -> Font {
        if word.contains(where: { $0.isFarEastScript }) {
            return .system(size: 58, weight: .regular, design: .serif)
        }
        if word.contains(where: { $0.isCyrillicScript }) {
            return .custom("Georgia-BoldItalic", size: 76)
        }
        return .custom("SnellRoundhand-Black", size: 86)
    }

    @MainActor
    private func runLoop() async {
        while !Task.isCancelled {
            let phrase = Self.phrases[index % Self.phrases.count]
            progress = 0
            withAnimation(.easeOut(duration: 0.2)) { opacity = 1 }

            let duration = 0.7 + Double(max(phrase.word.count, 3)) * 0.085
            withAnimation(.linear(duration: duration)) { progress = 1 }

            let step = UInt64(duration * 1_000_000_000) / UInt64(max(phrase.word.count, 1))
            for _ in phrase.word {
                if Task.isCancelled { return }
                Haptics.soft()
                try? await Task.sleep(nanoseconds: step)
            }

            try? await Task.sleep(nanoseconds: 1_100_000_000)
            if Task.isCancelled { return }

            withAnimation(.easeIn(duration: 0.45)) { opacity = 0 }
            try? await Task.sleep(nanoseconds: 520_000_000)
            if Task.isCancelled { return }

            index += 1
        }
    }
}
