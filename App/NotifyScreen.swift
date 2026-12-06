import SwiftUI
import UserNotifications

final class Notifier: ObservableObject {
    @Published var authorized = false
    @Published var pending: [UNNotificationRequest] = []
    @Published var statusText = "Статус не определён"

    init() {
        refresh()
    }

    func refresh() {
        let center = UNUserNotificationCenter.current()

        center.getNotificationSettings { settings in
            let allowed = settings.authorizationStatus == .authorized
                || settings.authorizationStatus == .provisional
                || settings.authorizationStatus == .ephemeral
            DispatchQueue.main.async {
                self.authorized = allowed
                switch settings.authorizationStatus {
                case .authorized: self.statusText = "Разрешено"
                case .provisional: self.statusText = "Тихое разрешение"
                case .denied: self.statusText = "Запрещено в настройках"
                case .notDetermined: self.statusText = "Нужно разрешение"
                case .ephemeral: self.statusText = "Временное разрешение"
                @unknown default: self.statusText = "Неизвестно"
                }
            }
        }

        center.getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                self.pending = requests
            }
        }
    }

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                self.authorized = granted
                self.refresh()
            }
        }
    }

    func schedule(after seconds: TimeInterval, repeatCount: Int, title: String, body: String) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else {
                DispatchQueue.main.async { self.refresh() }
                return
            }
            for index in 0..<max(1, repeatCount) {
                let content = UNMutableNotificationContent()
                content.title = title
                content.body = body
                content.sound = .default
                content.badge = NSNumber(value: index + 1)

                let delay = seconds * Double(index + 1)
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "glasslab-\(UUID().uuidString)",
                    content: content,
                    trigger: trigger
                )
                center.add(request) { _ in }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self.refresh()
            }
        }
    }

    func cancelAll() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.refresh()
        }
    }
}

struct NotifyScreen: View {
    @StateObject private var notifier = Notifier()
    @State private var delay: Double = 10
    @State private var repeatCount: Int = 1
    @State private var message = "Стекло готово ✨"

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ScreenHeader(title: "Уведомления", subtitle: "Локальный пуш через заданное время")

                GlassCard(title: "Разрешение", subtitle: notifier.statusText, tint: .orange.opacity(0.16)) {
                    HStack(spacing: 10) {
                        GlassButton(
                            title: notifier.authorized ? "Разрешено" : "Разрешить",
                            systemImage: notifier.authorized ? "checkmark.seal.fill" : "bell.fill",
                            tint: notifier.authorized ? .green : .orange
                        ) {
                            notifier.requestPermission()
                        }
                        GlassButton(title: "Обновить", systemImage: "arrow.clockwise", tint: .cyan) {
                            notifier.refresh()
                        }
                    }
                }

                GlassCard(title: "Когда напомнить", subtitle: "От 3 секунд до 2 минут") {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Через \(Int(delay)) сек")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                                .contentTransition(.numericText())
                            Spacer()
                            Text("×\(repeatCount)")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundStyle(.cyan)
                        }

                        Slider(value: $delay, in: 3...120, step: 1)
                            .tint(.cyan)

                        HStack(spacing: 8) {
                            ForEach([5, 10, 30, 60], id: \.self) { preset in
                                Button {
                                    Haptics.soft()
                                    withAnimation(.snappy) { delay = Double(preset) }
                                } label: {
                                    Text("\(preset)с")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(delay == Double(preset) ? .black : .white.opacity(0.8))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 7)
                                        .background {
                                            Capsule().fill(delay == Double(preset) ? Color.cyan : Color.white.opacity(0.1))
                                        }
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        Stepper("Повторов: \(repeatCount)", value: $repeatCount, in: 1...5)
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.8))

                        TextField("Текст уведомления", text: $message)
                            .textFieldStyle(.plain)
                            .font(.system(size: 14))
                            .foregroundStyle(.white)
                            .padding(12)
                            .background {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(.white.opacity(0.08))
                            }
                    }
                }

                GlassButton(title: "Запланировать уведомление", systemImage: "bell.badge.fill", tint: .mint) {
                    notifier.schedule(after: delay, repeatCount: repeatCount, title: "Glass Lab", body: message)
                    Haptics.success()
                }

                GlassCard(title: "В очереди", subtitle: "Запланированные уведомления: \(notifier.pending.count)") {
                    if notifier.pending.isEmpty {
                        Text("Пока ничего не запланировано")
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.5))
                    } else {
                        VStack(spacing: 8) {
                            ForEach(notifier.pending, id: \.identifier) { request in
                                HStack(spacing: 10) {
                                    Image(systemName: "clock.fill")
                                        .font(.system(size: 12))
                                        .foregroundStyle(.cyan)
                                    Text(request.content.body)
                                        .font(.system(size: 13))
                                        .foregroundStyle(.white.opacity(0.85))
                                        .lineLimit(1)
                                    Spacer()
                                    if let trigger = request.trigger as? UNTimeIntervalNotificationTrigger {
                                        Text(timeText(trigger.timeInterval))
                                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                                            .foregroundStyle(.white.opacity(0.55))
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }

                    if !notifier.pending.isEmpty {
                        GlassButton(title: "Отменить всё", systemImage: "xmark.circle.fill", tint: .red) {
                            notifier.cancelAll()
                        }
                        .padding(.top, 6)
                    }
                }

                Text("Уведомление придёт, даже если приложение свёрнуто. В открытом приложении баннер тоже показывается.")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.4))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 10)
                    .padding(.bottom, 8)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .onAppear { notifier.refresh() }
    }

    private func timeText(_ interval: TimeInterval) -> String {
        if interval < 60 {
            return "\(Int(interval.rounded()))с"
        }
        let minutes = interval / 60
        return String(format: "%.1fм", minutes)
    }
}
