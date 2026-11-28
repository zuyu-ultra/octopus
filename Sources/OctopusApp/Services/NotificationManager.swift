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

    func statusText(l10n: L10n) -> String {
        guard isSupportedInCurrentProcess else { return l10n.notifNeedsBundle }
        switch authState {
        case .authorized: return l10n.notifAuthAuthorized
        case .denied: return l10n.notifAuthDenied
        case .notDetermined: return l10n.notifAuthNotDetermined
        }
    }

    enum AuthState { case authorized, denied, notDetermined }
    var authState: AuthState = .notDetermined

    func refreshStatus() async {
        guard isSupportedInCurrentProcess else {
            authState = .notDetermined
            isAuthorized = false
            return
        }
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional:
            authState = .authorized
            isAuthorized = true
        case .denied:
            authState = .denied
            isAuthorized = false
        default:
            authState = .notDetermined
            isAuthorized = false
        }
    }

    func requestAuthorization() async -> Bool {
        guard isSupportedInCurrentProcess else { return false }
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            await refreshStatus()
            return granted
        } catch {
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

    func sendTestNotification(l10n: L10n) async -> String {
        guard isSupportedInCurrentProcess else {
            return l10n.notifNeedsBundle
        }
        let granted = await requestAuthorization()
        guard granted else {
            return l10n.notifAuthDenied
        }

        let content = UNMutableNotificationContent()
        content.title = l10n.testNotificationTitle
        content.body = l10n.testNotificationBody
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
        let request = UNNotificationRequest(identifier: "octopus.test.\(UUID().uuidString)", content: content, trigger: trigger)
        do {
            try await UNUserNotificationCenter.current().add(request)
            return l10n.testNotificationSent
        } catch {
            return error.localizedDescription
        }
    }
}
