import SwiftUI

struct HelloScreen: View {
    @State private var showAnimation = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ScreenHeader(title: "Привет", subtitle: "Анимация письма на разных языках")

                GlassCard(title: "Как это выглядит", subtitle: "Слово печатается по буквам на стекле", tint: .mint.opacity(0.16)) {
                    VStack(spacing: 16) {
                        Text("Привет")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, .white.opacity(0.55)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 34)
                            .glassSurface(cornerRadius: 26, tint: .white.opacity(0.1))

                        Text("16 языков, тактильный отклик на каждую букву, мягкое затухание и повтор по кругу.")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.55))
                            .multilineTextAlignment(.center)
                    }
                }

                GlassButton(title: "Открыть анимацию", systemImage: "play.fill", tint: .mint) {
                    showAnimation = true
                }

                GlassCard(title: "Языки", subtitle: "Что будет напечатано") {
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

struct HelloAnimationView: View {
    struct Phrase: Hashable {
        let word: String
        let lang: String
    }

    static let phrases: [Phrase] = [
        Phrase(word: "Привет", lang: "RU"),
        Phrase(word: "Hello", lang: "EN"),
        Phrase(word: "Hola", lang: "ES"),
        Phrase(word: "Bonjour", lang: "FR"),
        Phrase(word: "Ciao", lang: "IT"),
        Phrase(word: "Hallo", lang: "DE"),
        Phrase(word: "Olá", lang: "PT"),
        Phrase(word: "こんにちは", lang: "JA"),
        Phrase(word: "안녕하세요", lang: "KO"),
        Phrase(word: "你好", lang: "ZH"),
        Phrase(word: "Merhaba", lang: "TR"),
        Phrase(word: "Ahoj", lang: "CS"),
        Phrase(word: "Γειά σου", lang: "EL"),
        Phrase(word: "Сәлем", lang: "KK"),
        Phrase(word: "नमस्ते", lang: "HI"),
        Phrase(word: "Hej", lang: "SV")
    ]

    @Environment(\.dismiss) private var dismiss
    @State private var typed = ""
    @State private var index = 0
    @State private var opacity: Double = 1
    @State private var caret = true

    private var current: Phrase { Self.phrases[index % Self.phrases.count] }

    var body: some View {
        ZStack {
            AuroraBackground()

            VStack(spacing: 26) {
                Spacer(minLength: 40)

                VStack(spacing: 18) {
                    Text(current.lang)
                        .font(.system(size: 11, weight: .bold))
                        .kerning(2)
                        .foregroundStyle(.white.opacity(0.45))

                    HStack(spacing: 4) {
                        Text(typed.isEmpty ? " " : typed)
                            .font(.system(size: 46, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, .white.opacity(0.6)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .minimumScaleFactor(0.4)
                            .lineLimit(1)
                            .shadow(color: .cyan.opacity(0.35), radius: 18)

                        Rectangle()
                            .fill(.white.opacity(caret ? 0.9 : 0))
                            .frame(width: 3, height: 42)
                            .clipShape(Capsule())
                    }
                    .frame(minHeight: 90)
                    .padding(.horizontal, 26)
                    .padding(.vertical, 30)
                    .frame(maxWidth: .infinity)
                    .glassSurface(cornerRadius: 34, tint: .white.opacity(0.12))
                    .opacity(opacity)
                }
                .padding(.horizontal, 24)

                Spacer()

                HStack(spacing: 8) {
                    ForEach(Self.phrases.indices, id: \.self) { item in
                        Circle()
                            .fill(item == index % Self.phrases.count ? Color.white : Color.white.opacity(0.22))
                            .frame(width: item == index % Self.phrases.count ? 8 : 5,
                                   height: item == index % Self.phrases.count ? 8 : 5)
                    }
                }
                .animation(.snappy, value: index)

                GlassButton(title: "Закрыть", systemImage: "xmark", tint: .white) {
                    dismiss()
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .preferredColorScheme(.dark)
        .task { await runLoop() }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                caret = false
            }
        }
    }

    @MainActor
    private func runLoop() async {
        while !Task.isCancelled {
            let phrase = Self.phrases[index % Self.phrases.count].word

            withAnimation(.easeOut(duration: 0.25)) { opacity = 1 }
            typed = ""

            for character in phrase {
                if Task.isCancelled { return }
                typed.append(character)
                Haptics.soft()
                try? await Task.sleep(nanoseconds: 85_000_000)
            }

            try? await Task.sleep(nanoseconds: 1_400_000_000)
            if Task.isCancelled { return }

            withAnimation(.easeIn(duration: 0.35)) { opacity = 0 }
            try? await Task.sleep(nanoseconds: 450_000_000)

            if Task.isCancelled { return }
            index += 1
        }
    }
}
