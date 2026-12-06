import SwiftUI

struct GlassLabScreen: View {
    @State private var morph: CGFloat = 0
    @State private var radius: CGFloat = 26
    @State private var light = 0.35
    @State private var index = 0
    @State private var showScanner = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ScreenHeader(title: "Лаборатория", subtitle: "Стекло, свет и преломление")

                GlassCard(title: "Линза", subtitle: "Кружок, который можно морфить") {
                    ZStack {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(.black.opacity(0.35))

                        Circle()
                            .fill(.clear)
                            .glassSurface(cornerRadius: radius, tint: .cyan.opacity(0.18), interactive: true)
                            .frame(width: 130, height: 130)
                            .overlay {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [.white.opacity(light), .clear, .black.opacity(0.3)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                                    .frame(width: 130, height: 130)
                            }
                            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                            .shadow(color: .cyan.opacity(0.4), radius: 20)

                        Text("⛱")
                            .font(.system(size: 44))
                    }
                    .frame(height: 200)

                    HStack {
                        Text("Скругление")
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.75))
                        Slider(value: $radius, in: 0...65)
                            .tint(.cyan)
                    }
                    HStack {
                        Text("Блик")
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.75))
                        Slider(value: $light, in: 0...0.9)
                            .tint(.mint)
                    }
                }

                GlassCard(title: "Отражения", subtitle: "Слой бликов на разных фигурах") {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(["circle.fill", "capsule.fill", "square.fill", "hexagon.fill", "diamond.fill", "drop.fill"], id: \.self) { shape in
                            Image(systemName: shape)
                                .font(.system(size: 26))
                                .foregroundStyle(.white.opacity(0.9))
                                .frame(maxWidth: .infinity)
                                .frame(height: 70)
                                .glassSurface(cornerRadius: 22, tint: .white.opacity(0.14), interactive: true)
                        }
                    }
                }

                GlassCard(title: "Преломление", subtitle: "Сдвиг содержимого под стеклом") {
                    VStack(spacing: 10) {
                        Slider(value: $morph, in: 0...1)
                            .tint(.purple)
                        HStack(spacing: 6) {
                            ForEach(0..<24) { i in
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .fill(Color.cyan.opacity(0.8))
                                    .frame(width: 5, height: 10 + 24 * abs(sin(Double(i) * 0.6 + morph * 6)))
                            }
                        }
                        .frame(height: 44)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 6)
                        .background {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(.white.opacity(0.06))
                        }
                    }
                }

                GlassCard(title: "Стеклянный сканер", subtitle: "Сетка с плавающей рамкой") {
                    GeometryReader { geo in
                        let items = 6
                        let size = (geo.size.width - CGFloat(items - 1) * 8) / CGFloat(items)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: items), spacing: 8) {
                            ForEach(0..<(items * 3), id: \.self) { i in
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color.white.opacity(0.06))
                                    .frame(height: size)
                                    .overlay {
                                        if i == index {
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .fill(.clear)
                                                .glassSurface(cornerRadius: 12, tint: .mint.opacity(0.35), interactive: true)
                                        }
                                    }
                            }
                        }
                    }
                    .frame(height: 190)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true)) {
                            index = 11
                        }
                    }
                }

                GlassCard(title: "Ссылки", subtitle: "Готовые ссылки на референсы") {
                    VStack(alignment: .leading, spacing: 8) {
                        link("Human Interface Guidelines — Materials", "https://developer.apple.com/design/human-interface-guidelines/materials")
                        link("Apple — Adopting Liquid Glass", "https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass")
                        link("SwiftUI glassEffect", "https://developer.apple.com/documentation/swiftui/view/glasseffect(_:in:)")
                    }
                }
                .padding(.bottom, 8)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)
        }
    }

    private func link(_ title: String, _ url: String) -> some View {
        Link(destination: URL(string: url)!) {
            HStack {
                Image(systemName: "link")
                    .font(.system(size: 12))
                    .foregroundStyle(.cyan)
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white.opacity(0.35))
            }
            .padding(10)
            .background {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(.white.opacity(0.06))
            }
        }
    }
}
