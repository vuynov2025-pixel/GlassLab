import SwiftUI

// MARK: - Home

struct PetHomeView: View {
    @ObservedObject var model: PetModel
    @State private var bounce: CGFloat = 1
    @State private var floatUp = false

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                header

                VStack(spacing: 10) {
                    VerityAvatar(mood: model.mood, moodProgress: model.satiety, scale: bounce)
                        .offset(y: floatUp ? -6 : 6)
                        .onTapGesture {
                            model.pet()
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.45)) { bounce = 1.06 }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { bounce = 1 }
                            }
                        }

                    Text(model.mood.label)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 7)
                        .glassSurface(cornerRadius: 20, tint: .white.opacity(0.1))

                    Text(model.lastAction)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.6))
                }
                .padding(.vertical, 10)

                VStack(spacing: 10) {
                    meter("Сытость", value: model.satiety, icon: "fork.knife", tint: .orange)
                    meter("Энергия", value: model.energy, icon: "bolt.fill", tint: .yellow)
                    meter("Радость", value: model.joy, icon: "heart.fill", tint: .pink)
                    meter("Доверие", value: model.trust, icon: "shield.lefthalf.filled", tint: .mint)
                }
                .padding(16)
                .glassSurface(cornerRadius: 28)

                HStack(spacing: 10) {
                    quick("Покормить", icon: "fork.knife", tint: .orange) { model.feed() }
                    quick("Играть", icon: "tennisball.fill", tint: .green) { model.play() }
                    quick(model.sleeping ? "Разбудить" : "Спать", icon: model.sleeping ? "sun.max.fill" : "moon.fill", tint: .indigo) {
                        model.toggleSleep()
                    }
                }

                Text("Нажмите на \(model.name), чтобы погладить")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.4))
                    .padding(.bottom, 6)
            }
            .padding(.horizontal, 16)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                floatUp = true
            }
        }
    }

    private var header: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text(model.name)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("\(model.levelTitle) · \(model.ageDays) дн. вместе")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(model.streak)")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.yellow)
                Text("дней подряд")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.5))
            }
        }
        .padding(.top, 10)
    }

    private func meter(_ title: String, value: Double, icon: String, tint: Color) -> some View {
        VStack(spacing: 6) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
                Spacer()
                Text("\(Int(value * 100))%")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.55))
                    .contentTransition(.numericText())
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.1))
                    Capsule()
                        .fill(LinearGradient(colors: [tint.opacity(0.85), tint], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(6, geo.size.width * value))
                        .shadow(color: tint.opacity(0.5), radius: 6)
                }
            }
            .frame(height: 8)
        }
    }

    private func quick(_ title: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .glassSurface(cornerRadius: 20, tint: tint.opacity(0.16), interactive: true)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Care

struct CareView: View {
    @ObservedObject var model: PetModel

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header("Уход", "Чем занять \(model.name)")

                careCard("Покормить", "Еда поднимает сытость", icon: "fork.knife", tint: .orange, disabled: model.satiety > 0.95) {
                    model.feed()
                }
                careCard("Поиграть", "Радость растёт, энергия падает", icon: "tennisball.fill", tint: .green, disabled: model.energy < 0.15) {
                    model.play()
                }
                careCard("Погладить", "Быстрый способ поднять доверие", icon: "hand.tap.fill", tint: .pink, disabled: false) {
                    model.pet()
                }
                careCard(model.sleeping ? "Разбудить" : "Уложить спать", "Сон восстанавливает энергию", icon: "moon.stars.fill", tint: .indigo, disabled: false) {
                    model.toggleSleep()
                }

                if model.needsAttention {
                    Text("\(model.name) нуждается в заботе")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.orange)
                        .padding(.bottom, 8)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func header(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text(subtitle)
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.55))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 10)
    }

    private func careCard(_ title: String, _ subtitle: String, icon: String, tint: Color, disabled: Bool, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(tint.opacity(0.16)))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(disabled ? 0.45 : 0.95))
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.5))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white.opacity(0.3))
            }
            .padding(14)
            .glassSurface(cornerRadius: 24, tint: tint.opacity(0.08), interactive: true)
            .opacity(disabled ? 0.6 : 1)
        }
        .buttonStyle(.plain)
        .disabled(disabled)
    }
}

// MARK: - Stats

struct StatsView: View {
    @ObservedObject var model: PetModel

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Статистика")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Как менялось состояние")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.55))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 10)

                GlassCard(title: "Настроение за время", subtitle: "Последние 24 отметки") {
                    Chart(values: model.history)
                        .frame(height: 150)
                }

                HStack(spacing: 10) {
                    statTile("Всего кликов", "\(model.heartBeat)", .cyan)
                    statTile("Дней вместе", "\(model.ageDays)", .purple)
                }

                GlassCard(title: "Достижения", subtitle: "Верность отмечает успехи") {
                    VStack(spacing: 8) {
                        achievement("Первый корм", unlocked: model.satiety > 0.7)
                        achievement("Полное доверие", unlocked: model.trust > 0.9)
                        achievement("Идеальный день", unlocked: model.satiety > 0.8 && model.joy > 0.8 && model.energy > 0.8)
                        achievement("Неделя вместе", unlocked: model.ageDays >= 7)
                    }
                }
                .padding(.bottom, 8)
            }
            .padding(.horizontal, 16)
        }
    }

    private func statTile(_ title: String, _ value: String, _ tint: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(tint)
            Text(title)
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.55))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .glassSurface(cornerRadius: 22, tint: tint.opacity(0.12))
    }

    private func achievement(_ title: String, unlocked: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: unlocked ? "checkmark.seal.fill" : "seal")
                .font(.system(size: 14))
                .foregroundStyle(unlocked ? .mint : .white.opacity(0.3))
            Text(title)
                .font(.system(size: 13, weight: unlocked ? .semibold : .regular))
                .foregroundStyle(.white.opacity(unlocked ? 0.9 : 0.45))
            Spacer()
        }
    }
}

struct Chart: View {
    let values: [Double]

    var body: some View {
        GeometryReader { geo in
            let maxValue: Double = 1
            let stepX = values.count > 1 ? geo.size.width / CGFloat(values.count - 1) : geo.size.width

            ZStack(alignment: .bottom) {
                Path { path in
                    for (index, value) in values.enumerated() {
                        let x = CGFloat(index) * stepX
                        let y = geo.size.height * (1 - CGFloat(min(max(value / maxValue, 0), 1)))
                        if index == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }
                .stroke(
                    LinearGradient(colors: [.cyan, .mint], startPoint: .leading, endPoint: .trailing),
                    style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                )

                ForEach(values.indices, id: \.self) { index in
                    Circle()
                        .fill(.white)
                        .frame(width: 4, height: 4)
                        .position(
                            x: CGFloat(index) * stepX,
                            y: geo.size.height * (1 - CGFloat(min(max(values[index], 0), 1)))
                        )
                }
            }
        }
    }
}

// MARK: - Settings

struct SettingsView: View {
    @ObservedObject var model: PetModel
    @State private var confirmReset = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Настройки")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Имя и поведение питомца")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.55))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 10)

                GlassCard(title: "Имя", subtitle: "Как называть питомца") {
                    TextField("Имя", text: $model.name)
                        .textFieldStyle(.plain)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(.white.opacity(0.08)))
                }

                GlassCard(title: "Состояние", subtitle: "Текущие показатели") {
                    VStack(spacing: 6) {
                        infoRow("Настроение", model.mood.label)
                        infoRow("Возраст", "\(model.ageDays) дн.")
                        infoRow("Сон", model.sleeping ? "Спит" : "Бодрствует")
                    }
                }

                Button {
                    confirmReset = true
                } label: {
                    Text("Сбросить питомца")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .glassSurface(cornerRadius: 20, tint: .red.opacity(0.18), interactive: true)
                }
                .buttonStyle(.plain)

                Text("Verity · сделано с любовью")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.3))
                    .padding(.bottom, 8)
            }
            .padding(.horizontal, 16)
        }
        .alert("Сбросить питомца?", isPresented: $confirmReset) {
            Button("Отмена", role: .cancel) {}
            Button("Сбросить", role: .destructive) { model.reset() }
        }
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.6))
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white.opacity(0.9))
        }
    }
}
