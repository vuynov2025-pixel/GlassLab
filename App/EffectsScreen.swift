import SwiftUI

struct EffectsScreen: View {
    @State private var windowOffset: CGSize = .zero
    @State private var windowDrag: CGSize = .zero
    @State private var blobOffset: CGSize = .zero
    @State private var blobDrag: CGSize = .zero
    @State private var tilt: CGSize = .zero
    @State private var breathe = false
    @State private var merge: CGFloat = 26
    @State private var shine = false
    @State private var counter = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ScreenHeader(title: "Эффекты", subtitle: "Плавающее стекло, блики и тактильность")

                GlassCard(title: "Плавающее окно", subtitle: "Перетащите его по экрану", tint: .purple.opacity(0.2)) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.06), .white.opacity(0.02)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: 24, style: .continuous)
                                    .strokeBorder(.white.opacity(0.08), lineWidth: 1)
                            }

                        VStack(spacing: 8) {
                            Image(systemName: "hand.draw.fill")
                                .font(.system(size: 22))
                                .foregroundStyle(.white.opacity(0.35))
                            Text("сюда можно тащить")
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.3))
                        }

                        floatingWindow
                            .offset(x: windowOffset.width + windowDrag.width,
                                    y: windowOffset.height + windowDrag.height)
                            .gesture(
                                DragGesture()
                                    .onChanged { value in
                                        windowDrag = value.translation
                                    }
                                    .onEnded { value in
                                        windowOffset.width += value.translation.width
                                        windowOffset.height += value.translation.height
                                        windowDrag = .zero
                                        Haptics.soft()
                                    }
                            )
                    }
                    .frame(height: 250)
                    .clipped()

                    HStack(spacing: 10) {
                        GlassButton(title: "Сброс", systemImage: "arrow.counterclockwise") {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                windowOffset = .zero
                            }
                        }
                        GlassButton(title: "В центр", systemImage: "scope", tint: .mint) {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                windowOffset = CGSize(width: 20, height: -30)
                            }
                        }
                    }
                }

                GlassCard(title: "Слияние капель", subtitle: "Тяните палец по полю") {
                    ZStack {
                        ForEach(0..<3) { index in
                            let spread = CGFloat(index) * 34 - 34
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.cyan.opacity(0.75), .purple.opacity(0.6)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 78, height: 78)
                                .blur(radius: 1)
                                .blendMode(.plusLighter)
                                .offset(
                                    x: spread + blobOffset.width + blobDrag.width,
                                    y: (blobOffset.height + blobDrag.height) * (index == 1 ? 1.0 : 0.6)
                                )
                        }
                    }
                    .frame(height: 170)
                    .frame(maxWidth: .infinity)
                    .background {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(.black.opacity(0.25))
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                blobDrag = value.translation
                            }
                            .onEnded { _ in
                                blobOffset.width += blobDrag.width
                                blobOffset.height += blobDrag.height
                                blobDrag = .zero
                                Haptics.rigid()
                            }
                    )

                    HStack {
                        Text("Радиус склейки")
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.8))
                        Spacer()
                        Text("\(Int(merge))")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(.mint)
                    }
                    Slider(value: $merge, in: 0...60)
                        .tint(.mint)
                }

                GlassCard(title: "3D-наклон", subtitle: "Панель следит за пальцем") {
                    VStack(spacing: 14) {
                        Text("Liquid Glass")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                            .glassSurface(cornerRadius: 24, tint: .cyan.opacity(0.25), interactive: true)
                            .rotation3DEffect(.degrees(Double(tilt.width) / 6), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
                            .rotation3DEffect(.degrees(Double(-tilt.height) / 6), axis: (x: 1, y: 0, z: 0), perspective: 0.6)
                            .shadow(color: .cyan.opacity(0.3), radius: 18, y: 10)
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        tilt = value.translation
                                    }
                                    .onEnded { _ in
                                        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                                            tilt = .zero
                                        }
                                    }
                            )
                        Text("Потяните панель в сторону")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }

                GlassCard(title: "Тактильность", subtitle: "Разные типы отклика") {
                    VStack(spacing: 10) {
                        HStack(spacing: 10) {
                            GlassButton(title: "Мягкий", systemImage: "waveform", tint: .mint) { Haptics.soft() }
                            GlassButton(title: "Жёсткий", systemImage: "bolt.fill", tint: .orange) { Haptics.rigid() }
                        }
                        HStack(spacing: 10) {
                            GlassButton(title: "Успех", systemImage: "checkmark.circle.fill", tint: .green) { Haptics.success() }
                            GlassButton(title: "Внимание", systemImage: "exclamationmark.triangle.fill", tint: .yellow) { Haptics.warning() }
                        }
                    }
                }

                GlassCard(title: "Блик", subtitle: "Переливающаяся надпись") {
                    ZStack {
                        Text("LIQUID GLASS")
                            .font(.system(size: 26, weight: .black, design: .rounded))
                            .kerning(2)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: shine
                                        ? [.white, .cyan, .white.opacity(0.4)]
                                        : [.white.opacity(0.45), .white, .white.opacity(0.45)],
                                    startPoint: shine ? .topLeading : .bottomTrailing,
                                    endPoint: shine ? .bottomTrailing : .topLeading
                                )
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 26)
                    .glassSurface(cornerRadius: 24, tint: .white.opacity(0.1))
                    .onAppear {
                        withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                            shine = true
                        }
                    }
                }

                GlassCard(title: "Счётчик", subtitle: "Пружинная анимация числа") {
                    HStack(spacing: 14) {
                        GlassIconButton(systemImage: "minus", tint: .red) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                                counter = max(0, counter - 1)
                            }
                        }
                        Text("\(counter)")
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .contentTransition(.numericText())
                            .frame(maxWidth: .infinity)
                        GlassIconButton(systemImage: "plus", tint: .green) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                                counter += 1
                            }
                        }
                    }
                }
                .padding(.bottom, 8)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
    }

    private var floatingWindow: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Circle().fill(.red.opacity(0.8)).frame(width: 8, height: 8)
                Circle().fill(.yellow.opacity(0.8)).frame(width: 8, height: 8)
                Circle().fill(.green.opacity(0.8)).frame(width: 8, height: 8)
                Spacer()
                Text("glass")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.45))
            }
            Text("Окно из стекла")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
            Text("Тянется и не ломает вёрстку")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.6))
        }
        .padding(14)
        .frame(width: 190)
        .glassSurface(cornerRadius: merge > 40 ? 8 : 22, tint: .cyan.opacity(0.22), interactive: true)
        .scaleEffect(breathe ? 1.02 : 1)
        .onAppear {
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                breathe = true
            }
        }
    }
}
