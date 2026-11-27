import Foundation
import UserNotifications
import OctopusCore

@MainActor
@Observable
final class NotificationManager {
    static let shared = NotificationManager()

    var authorizationStatusText: String = "未检查"
    var isAuthorized: Bool = false

    private let planner = ReminderPlanner()

    /// `UNUserNotificationCenter.current()` requires running inside a `.app` bundle with a valid bundle identifier.
    var isSupportedInCurrentProcess: Bool {
        Bundle.main.bundleIdentifier != nil && Bundle.main.bundleURL.pathExtension == "app"
    }

    func refreshStatus() async {
        guard isSupportedInCurrentProcess else {
            authorizationStatusText = "需通过 Octopus.app 启动以启用系统通知"
            isAuthorized = false
            return
        }
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional:
            authorizationStatusText = "已授权"
            isAuthorized = true
        case .denied:
            authorizationStatusText = "已被系统拒绝（请在系统设置 → 通知中开启）"
            isAuthorized = false
        case .notDetermined:
            authorizationStatusText = "尚未请求权限"
            isAuthorized = false
        @unknown default:
            authorizationStatusText = "未知状态"
            isAuthorized = false
        }
    }

    func requestAuthorization() async -> Bool {
        guard isSupportedInCurrentProcess else {
            authorizationStatusText = "需通过 Octopus.app 启动以启用系统通知"
            return false
        }
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            await refreshStatus()
            return granted
        } catch {
            authorizationStatusText = "权限请求失败：\(error.localizedDescription)"
            return false
        }
    }

    func rescheduleAll(subscriptions: [Subscription], settings: AppSettings) async {
        guard isSupportedInCurrentProcess else { return }

        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        let existingIds = pending
            .map(\.identifier)
            .filter { $0.hasPrefix("octopus.sub.") }
        if !existingIds.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: existingIds)
        }

        guard settings.notificationsEnabled else { return }

        let scheduled = planner.buildReminders(subscriptions: subscriptions, settings: settings)
        for item in scheduled {
            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default

            let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: item.fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            let request = UNNotificationRequest(identifier: item.identifier, content: content, trigger: trigger)
            try? await center.add(request)
        }
    }

    func sendTestNotification() async -> String {
        guard isSupportedInCurrentProcess else {
            return "请通过 build/Octopus.app 启动后测试系统通知"
        }
        let granted = await requestAuthorization()
        guard granted else {
            return "通知权限未开启，请在系统设置中允许 Octopus 发送通知"
        }

        let content = UNMutableNotificationContent()
        content.title = "Octopus 订阅提醒测试"
        content.body = "通知工作正常！后续会在会员到期前按设定时间提醒你。"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
        let request = UNNotificationRequest(identifier: "octopus.test.\(UUID().uuidString)", content: content, trigger: trigger)
        do {
            try await UNUserNotificationCenter.current().add(request)
            return "测试通知已发出（2 秒后到达）"
        } catch {
            return "发送测试通知失败：\(error.localizedDescription)"
        }
    }
}
