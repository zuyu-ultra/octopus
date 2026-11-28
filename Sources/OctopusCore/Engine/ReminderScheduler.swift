import Foundation

public struct ScheduledReminder: Equatable, Sendable {
    public let identifier: String
    public let subscriptionId: UUID
    public let title: String
    public let body: String
    public let fireDate: Date

    public init(
        identifier: String,
        subscriptionId: UUID,
        title: String,
        body: String,
        fireDate: Date
    ) {
        self.identifier = identifier
        self.subscriptionId = subscriptionId
        self.title = title
        self.body = body
        self.fireDate = fireDate
    }
}

public struct ReminderPlanner: Sendable {
    private let calendarEngine = BillingCalendarEngine()
    private let converter = CurrencyConverter()

    public init() {}

    /// Computes upcoming notification schedules for all active, non-muted subscriptions.
    public func buildReminders(
        subscriptions: [Subscription],
        settings: AppSettings,
        now: Date = Date(),
        calendar: Calendar = .isoMonday
    ) -> [ScheduledReminder] {
        guard settings.notificationsEnabled else { return [] }

        var reminders: [ScheduledReminder] = []

        for sub in subscriptions where sub.isActive && !sub.isDeleted {
            let daysBefore = sub.reminderDaysBefore ?? settings.defaultReminderDaysBefore
            // Negative value means muted for this subscription
            guard daysBefore >= 0 else { continue }

            guard let billingDate = nextTriggerableBillingDate(
                for: sub,
                daysBefore: daysBefore,
                hour: settings.reminderHour,
                minute: settings.reminderMinute,
                now: now,
                calendar: calendar
            ) else { continue }

            let fireDate = makeFireDate(
                billingDate: billingDate,
                daysBefore: daysBefore,
                hour: settings.reminderHour,
                minute: settings.reminderMinute,
                calendar: calendar
            )

            guard let fireDate, fireDate > now else { continue }

            let priceText = converter.format(amount: sub.amount, currency: sub.currency)
            let l10n = L10n(appLanguage: settings.language)
            let title = l10n.reminderNotificationTitle(sub.name)
            let body = l10n.reminderNotificationBody(
                name: sub.name,
                daysBefore: daysBefore,
                price: priceText,
                cycle: sub.cycle
            )

            reminders.append(
                ScheduledReminder(
                    identifier: "octopus.sub.\(sub.id.uuidString)",
                    subscriptionId: sub.id,
                    title: title,
                    body: body,
                    fireDate: fireDate
                )
            )
        }

        return reminders.sorted { $0.fireDate < $1.fireDate }
    }

    private func nextTriggerableBillingDate(
        for sub: Subscription,
        daysBefore: Int,
        hour: Int,
        minute: Int,
        now: Date,
        calendar: Calendar
    ) -> Date? {
        guard let firstCandidate = calendarEngine.nextBillingDate(for: sub, from: now, calendar: calendar) else {
            return nil
        }

        if let fireDate = makeFireDate(
            billingDate: firstCandidate,
            daysBefore: daysBefore,
            hour: hour,
            minute: minute,
            calendar: calendar
        ), fireDate > now {
            return firstCandidate
        }

        // If the reminder window for the immediate billing date already passed,
        // advance to the subsequent cycle so the next renewal is still scheduled.
        guard let dayAfterFirst = calendar.date(byAdding: .day, value: 1, to: firstCandidate) else {
            return nil
        }
        return calendarEngine.nextBillingDate(for: sub, from: dayAfterFirst, calendar: calendar)
    }

    private func makeFireDate(
        billingDate: Date,
        daysBefore: Int,
        hour: Int,
        minute: Int,
        calendar: Calendar
    ) -> Date? {
        guard let targetDay = calendar.date(byAdding: .day, value: -daysBefore, to: billingDate) else {
            return nil
        }
        var comps = calendar.dateComponents([.year, .month, .day], from: targetDay)
        comps.hour = min(max(hour, 0), 23)
        comps.minute = min(max(minute, 0), 59)
        comps.second = 0
        return calendar.date(from: comps)
    }
}
