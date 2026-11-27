import Foundation
import SwiftUI
import OctopusCore

enum PopoverPanel: Equatable {
    case calendar
    case dayDetail(Date)
    case editor(Subscription?, defaultDate: Date?)
    case search
    case insights
    case settings
}

@MainActor
@Observable
final class SubscriptionViewModel {
    private let persistence: LocalPersistence
    private let syncEngine: ICloudDriveSyncEngine
    let engine = BillingCalendarEngine()
    let converter = CurrencyConverter()

    var subscriptions: [Subscription] = []
    var settings: AppSettings = AppSettings()
    var displayedMonth: Date = Date()
    var activePanel: PopoverPanel = .calendar
    var statusBanner: String?
    var iCloudStatusText: String = "未开启"
    var lastSyncedAt: Date?
    var isSyncing: Bool = false

    init(
        persistence: LocalPersistence = LocalPersistence(),
        syncEngine: ICloudDriveSyncEngine = ICloudDriveSyncEngine()
    ) {
        self.persistence = persistence
        self.syncEngine = syncEngine
        loadInitialData()
        scheduleNotifications()
        if settings.iCloudSyncEnabled {
            syncWithICloudNow()
        }
    }

    func loadInitialData() {
        if persistence.fileExists(), let snapshot = try? persistence.load() {
            self.subscriptions = snapshot.subscriptions
            self.settings = snapshot.settings
        } else {
            self.subscriptions = SampleData.makeDemoSubscriptions()
            self.settings = AppSettings()
            save(triggerSync: false)
        }
        iCloudStatusText = settings.iCloudSyncEnabled ? "等待同步" : "未开启"
    }

    func save(triggerSync: Bool = true) {
        let snapshot = OctopusDataSnapshot(
            subscriptions: subscriptions,
            settings: settings,
            exportedAt: Date()
        )
        try? persistence.save(snapshot)
        scheduleNotifications()
        if triggerSync && settings.iCloudSyncEnabled {
            syncWithICloudNow()
        }
    }

    func syncWithICloudNow() {
        guard !isSyncing else { return }
        isSyncing = true
        iCloudStatusText = "同步中..."

        let localSnapshot = OctopusDataSnapshot(
            subscriptions: subscriptions,
            settings: settings,
            exportedAt: Date()
        )
        let engineRef = syncEngine

        Task.detached(priority: .utility) {
            let result = engineRef.sync(local: localSnapshot)
            await MainActor.run {
                self.isSyncing = false
                switch result {
                case .synced(let merged, let timestamp, _):
                    self.subscriptions = merged.subscriptions
                    self.settings = merged.settings
                    self.lastSyncedAt = timestamp
                    self.iCloudStatusText = "已同步"
                    let refreshed = OctopusDataSnapshot(
                        subscriptions: merged.subscriptions,
                        settings: merged.settings,
                        exportedAt: timestamp
                    )
                    try? self.persistence.save(refreshed)
                    self.scheduleNotifications()
                case .unavailable(let reason):
                    self.iCloudStatusText = reason
                case .failed(let reason):
                    self.iCloudStatusText = reason
                }
            }
        }
    }

    func scheduleNotifications() {
        let currentSubs = subscriptions
        let currentSettings = settings
        Task {
            await NotificationManager.shared.rescheduleAll(subscriptions: currentSubs, settings: currentSettings)
        }
    }

    // MARK: - Queries

    var activeSubscriptions: [Subscription] {
        subscriptions.filter { !$0.isDeleted }
    }

    var calendarCells: [CalendarDayCell] {
        engine.monthGrid(for: displayedMonth, subscriptions: subscriptions, today: Date())
    }

    var monthSummary: MonthSummary {
        engine.monthSummary(for: displayedMonth, subscriptions: subscriptions, settings: settings)
    }

    func subscriptions(on date: Date) -> [Subscription] {
        let comps = Calendar.isoMonday.dateComponents([.year, .month, .day], from: date)
        guard let year = comps.year, let month = comps.month, let day = comps.day else {
            return []
        }
        return activeSubscriptions.filter { sub in
            engine.billingDay(for: sub, inYear: year, month: month) == day
        }
        .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    // MARK: - CRUD

    func upsertSubscription(_ sub: Subscription) {
        var updated = sub
        updated.updatedAt = Date()
        if let idx = subscriptions.firstIndex(where: { $0.id == updated.id }) {
            subscriptions[idx] = updated
        } else {
            subscriptions.append(updated)
        }
        save()
    }

    func deleteSubscription(id: UUID) {
        guard let idx = subscriptions.firstIndex(where: { $0.id == id }) else { return }
        let now = Date()
        subscriptions[idx].deletedAt = now
        subscriptions[idx].updatedAt = now
        save()
    }

    func toggleSubscriptionActive(id: UUID) {
        guard let idx = subscriptions.firstIndex(where: { $0.id == id }) else { return }
        subscriptions[idx].isActive.toggle()
        subscriptions[idx].updatedAt = Date()
        save()
    }

    // MARK: - Calendar Navigation

    var displayedMonthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "MMMM, yyyy"
        return formatter.string(from: displayedMonth)
    }

    var preferredColorScheme: ColorScheme? {
        switch settings.appearance {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    func previousMonth() {
        if let prev = Calendar.isoMonday.date(byAdding: .month, value: -1, to: displayedMonth) {
            displayedMonth = prev
        }
    }

    func nextMonth() {
        if let next = Calendar.isoMonday.date(byAdding: .month, value: 1, to: displayedMonth) {
            displayedMonth = next
        }
    }

    func goToToday() {
        displayedMonth = Date()
    }

    func jumpToMonth(containing date: Date) {
        displayedMonth = date
        activePanel = .calendar
    }

    func cycleAppearance() {
        switch settings.appearance {
        case .system: settings.appearance = .light
        case .light: settings.appearance = .dark
        case .dark: settings.appearance = .system
        }
        settings.updatedAt = Date()
        save()
    }

    func formattedMonthlyTotal() -> String {
        converter.format(amount: monthSummary.normalizedMonthlyTotal, currency: settings.baseCurrency)
    }

    func formattedDueThisMonth() -> String {
        converter.format(amount: monthSummary.dueThisMonthTotal, currency: settings.baseCurrency)
    }

    func formattedPrice(for sub: Subscription) -> String {
        converter.format(amount: sub.amount, currency: sub.currency)
    }

    func formattedConvertedPrice(for sub: Subscription) -> String? {
        guard sub.currency != settings.baseCurrency else { return nil }
        let converted = converter.convert(
            amount: sub.amount,
            from: sub.currency,
            to: settings.baseCurrency,
            settings: settings
        )
        return "≈ \(converter.format(amount: converted, currency: settings.baseCurrency))"
    }
}
