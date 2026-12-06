import SwiftUI

// MARK: - Verity: the pet model

enum PetMood: String, CaseIterable {
    case happy, calm, hungry, sleepy, sad, excited

    var label: String {
        switch self {
        case .happy: return "Счастлив"
        case .calm: return "Спокоен"
        case .hungry: return "Голоден"
        case .sleepy: return "Сонный"
        case .sad: return "Грустит"
        case .excited: return "В восторге"
        }
    }
}

@MainActor
final class PetModel: ObservableObject {
    @AppStorage("verity.name") var name: String = "Verity"
    @AppStorage("verity.born") var born: Double = 0

    @Published var satiety: Double = 0.6
    @Published var energy: Double = 0.7
    @Published var joy: Double = 0.75
    @Published var trust: Double = 0.5
    @Published var sleeping: Bool = false
    @Published var lastAction: String = "Верность ждёт вас"
    @Published var streak: Int = 0
    @Published var heartBeat: Int = 0
    @Published var history: [Double] = []

    private var ticker: Timer?

    var mood: PetMood {
        if sleeping { return .sleepy }
        if satiety < 0.25 { return .hungry }
        if energy < 0.2 { return .sleepy }
        if joy > 0.9 { return .excited }
        if joy < 0.3 { return .sad }
        if satiety > 0.7 && joy > 0.6 { return .happy }
        return .calm
    }

    var needsAttention: Bool {
        satiety < 0.3 || energy < 0.25 || joy < 0.3
    }

    var ageDays: Int {
        guard born > 0 else { return 0 }
        return max(0, Int(Date().timeIntervalSince1970 - born) / 86_400)
    }

    var levelTitle: String {
        let score = (satiety + energy + joy + trust) / 4
        switch score {
        case 0.85...: return "Светится"
        case 0.65..<0.85: return "В форме"
        case 0.45..<0.65: return "Средне"
        case 0.25..<0.45: return "Нужен уход"
        default: return "Всё плохо"
        }
    }

    func startTicking() {
        if born == 0 { born = Date().timeIntervalSince1970 }
        if history.isEmpty { history = Array(repeating: 0.5, count: 24) }
        guard ticker == nil else { return }
        ticker = Timer.scheduledTimer(withTimeInterval: 20, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private func tick() {
        guard !sleeping else {
            energy = min(1, energy + 0.02)
            return
        }
        satiety = max(0, satiety - 0.004)
        energy = max(0, energy - 0.003)
        joy = max(0, joy - 0.002)
        heartBeat += 1
        if heartBeat % 20 == 0 {
            history.removeFirst()
            history.append((satiety + energy + joy) / 3)
        }
    }

    func feed() {
        satiety = min(1, satiety + 0.22)
        joy = min(1, joy + 0.05)
        lastAction = "\(name) с аппетитом поел"
        Haptics.success()
    }

    func play() {
        joy = min(1, joy + 0.2)
        energy = max(0, energy - 0.08)
        satiety = max(0, satiety - 0.03)
        trust = min(1, trust + 0.02)
        lastAction = "Вы поиграли с \(name)"
        Haptics.tap()
    }

    func pet() {
        joy = min(1, joy + 0.1)
        trust = min(1, trust + 0.04)
        lastAction = "\(name) мурлычет от прикосновения"
        Haptics.soft()
    }

    func toggleSleep() {
        sleeping.toggle()
        lastAction = sleeping ? "\(name) уснул" : "\(name) проснулся"
        Haptics.rigid()
    }

    func reset() {
        satiety = 0.6
        energy = 0.7
        joy = 0.75
        trust = 0.5
        sleeping = false
        history = Array(repeating: 0.5, count: 24)
        lastAction = "Всё началось заново"
    }
}

// MARK: - Pet avatar

struct VerityAvatar: View {
    var mood: PetMood
    var moodProgress: CGFloat
    var scale: CGFloat = 1

    var body: some View {
        ZStack {
            // Glass body
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(hue: 0.55, saturation: 0.55, brightness: 1).opacity(0.85),
                            Color(hue: 0.72, saturation: 0.6, brightness: 0.8).opacity(0.7),
                            Color(hue: 0.78, saturation: 0.5, brightness: 0.5).opacity(0.55)
                        ],
                        center: .init(x: 0.36, y: 0.3),
                        startRadius: 6,
                        endRadius: 150
                    )
                )
                .overlay {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.45), .clear, .white.opacity(0.12)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .glassSurface(cornerRadius: 999, tint: .cyan.opacity(0.18), interactive: true)
                .shadow(color: .cyan.opacity(0.35), radius: 28)

            // Eyes & mouth
            VStack(spacing: 22) {
                HStack(spacing: 46) {
                    eye(closed: mood == .sleepy || mood == .calm)
                    eye(closed: mood == .sleepy || mood == .calm)
                }
                mouth
            }
            .offset(y: -6)
        }
        .frame(width: 210, height: 210)
        .scaleEffect(scale)
        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: scale)
    }

    private func eye(closed: Bool) -> some View {
        Group {
            if closed {
                Capsule()
                    .fill(.white.opacity(0.85))
                    .frame(width: 22, height: 3)
            } else {
                Circle()
                    .fill(.white)
                    .frame(width: 16, height: 18)
                    .overlay {
                        Circle()
                            .fill(.black.opacity(0.85))
                            .frame(width: 8, height: 10)
                    }
            }
        }
    }

    @ViewBuilder
    private var mouth: some View {
        switch mood {
        case .excited, .happy:
            Capsule()
                .trim(from: 0.5, to: 1)
                .stroke(.white.opacity(0.9), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .frame(width: 38, height: 20)
                .rotationEffect(.degrees(180))
        case .sad:
            Capsule()
                .trim(from: 0.5, to: 1)
                .stroke(.white.opacity(0.9), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .frame(width: 34, height: 16)
        case .hungry:
            Circle()
                .fill(.white.opacity(0.85))
                .frame(width: 18, height: 18)
        case .sleepy:
            Capsule()
                .fill(.white.opacity(0.7))
                .frame(width: 26, height: 3)
        default:
            Capsule()
                .fill(.white.opacity(0.85))
                .frame(width: 30, height: 3)
        }
    }
}
