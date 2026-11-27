import Foundation

public struct CalendarDayCell: Identifiable, Sendable, Equatable {
    public let id: String
    public let date: Date
    public let dayNumber: Int
    public let isInCurrentMonth: Bool
    public let isToday: Bool
    public let subscriptions: [Subscription]

    public init(
        date: Date,
        dayNumber: Int,
        isInCurrentMonth: Bool,
        isToday: Bool,
        subscriptions: [Subscription]
    ) {
        let comps = Calendar.isoMonday.dateComponents([.year, .month, .day], from: date)
        self.id = "\(comps.year ?? 0)-\(comps.month ?? 0)-\(comps.day ?? 0)"
        self.date = date
        self.dayNumber = dayNumber
        self.isInCurrentMonth = isInCurrentMonth
        self.isToday = isToday
        self.subscriptions = subscriptions
    }

    public var hasMonthly: Bool {
        subscriptions.contains { $0.cycle == .monthly }
    }

    public var hasYearly: Bool {
        subscriptions.contains { $0.cycle == .yearly }
    }
}

public struct MonthSummary: Sendable, Equatable {
    public let totalActiveSubscriptions: Int
    public let newThisMonthCount: Int
    public let normalizedMonthlyTotal: Double
    public let dueThisMonthTotal: Double
    public let yearlyTotal: Double
    public let monthlyCount: Int
    public let yearlyCount: Int

    public init(
        totalActiveSubscriptions: Int,
        newThisMonthCount: Int,
        normalizedMonthlyTotal: Double,
        dueThisMonthTotal: Double,
        yearlyTotal: Double,
        monthlyCount: Int,
        yearlyCount: Int
    ) {
        self.totalActiveSubscriptions = totalActiveSubscriptions
        self.newThisMonthCount = newThisMonthCount
        self.normalizedMonthlyTotal = normalizedMonthlyTotal
        self.dueThisMonthTotal = dueThisMonthTotal
        self.yearlyTotal = yearlyTotal
        self.monthlyCount = monthlyCount
        self.yearlyCount = yearlyCount
    }
}

public extension Calendar {
    /// Gregorian calendar configured with Monday as the first day of the week (MON..SUN).
    static var isoMonday: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.firstWeekday = 2 // Monday
        cal.minimumDaysInFirstWeek = 4
        return cal
    }
}

public struct BillingCalendarEngine: Sendable {
    private let converter = CurrencyConverter()

    public init() {}

    /// Computes the billing day-of-month in `(year, month)` for a subscription,
    /// clamping month-end anchor days (e.g., 31st -> 28th/29th in February, 30th in April).
    /// Returns `nil` if the subscription does not bill in `(year, month)` (e.g., yearly on another month,
    /// or inactive/deleted, or before its `startDate` month).
    public func billingDay(
        for subscription: Subscription,
        inYear year: Int,
        month: Int,
        calendar: Calendar = .isoMonday
    ) -> Int? {
        guard subscription.isActive, !subscription.isDeleted else { return nil }

        let startComps = calendar.dateComponents([.year, .month, .day], from: subscription.startDate)
        guard let startYear = startComps.year,
              let startMonth = startComps.month,
              let anchorDay = startComps.day else {
            return nil
        }

        // Do not display occurrences before the subscription's start year/month.
        if year < startYear || (year == startYear && month < startMonth) {
            return nil
        }

        switch subscription.cycle {
        case .monthly:
            break
        case .yearly:
            guard month == startMonth else { return nil }
        }

        var targetComps = DateComponents()
        targetComps.year = year
        targetComps.month = month
        targetComps.day = 1

        guard let firstOfTargetMonth = calendar.date(from: targetComps),
              let dayRange = calendar.range(of: .day, in: .month, for: firstOfTargetMonth) else {
            return nil
        }

        return min(anchorDay, dayRange.upperBound - 1)
    }

    /// Generates a Monday-first calendar grid (35 or 42 cells) for the month containing `monthDate`.
    public func monthGrid(
        for monthDate: Date,
        subscriptions: [Subscription],
        today: Date = Date(),
        calendar: Calendar = .isoMonday
    ) -> [CalendarDayCell] {
        let monthComps = calendar.dateComponents([.year, .month], from: monthDate)
        guard let year = monthComps.year,
              let month = monthComps.month,
              let firstOfMonth = calendar.date(from: DateComponents(year: year, month: month, day: 1)),
              let daysInMonth = calendar.range(of: .day, in: .month, for: firstOfMonth)?.count else {
            return []
        }

        // Weekday in Gregorian: Sunday=1, Monday=2, ..., Saturday=7
        // Convert to Monday-based offset: Monday=0, ..., Sunday=6
        let firstWeekday = calendar.component(.weekday, from: firstOfMonth)
        let leadingDays = (firstWeekday + 5) % 7
        let totalCellsNeeded = leadingDays + daysInMonth
        let gridSize = totalCellsNeeded <= 35 ? 35 : 42

        guard let gridStartDate = calendar.date(byAdding: .day, value: -leadingDays, to: firstOfMonth) else {
            return []
        }

        let activeSubscriptions = subscriptions.filter { $0.isActive && !$0.isDeleted }
        let todayStart = calendar.startOfDay(for: today)

        // Pre-index subscriptions by (year, month, day) for the displayed month.
        var byDay: [Int: [Subscription]] = [:]
        for sub in activeSubscriptions {
            if let day = billingDay(for: sub, inYear: year, month: month, calendar: calendar) {
                byDay[day, default: []].append(sub)
            }
        }
        for (day, list) in byDay {
            byDay[day] = list.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }

        var cells: [CalendarDayCell] = []
        cells.reserveCapacity(gridSize)

        for offset in 0..<gridSize {
            guard let cellDate = calendar.date(byAdding: .day, value: offset, to: gridStartDate) else {
                continue
            }
            let comps = calendar.dateComponents([.year, .month, .day], from: cellDate)
            let isInCurrentMonth = (comps.year == year && comps.month == month)
            let dayNum = comps.day ?? 1
            let isToday = calendar.isDate(cellDate, inSameDayAs: todayStart)
            let cellSubs = isInCurrentMonth ? (byDay[dayNum] ?? []) : []

            cells.append(
                CalendarDayCell(
                    date: cellDate,
                    dayNumber: dayNum,
                    isInCurrentMonth: isInCurrentMonth,
                    isToday: isToday,
                    subscriptions: cellSubs
                )
            )
        }

        return cells
    }

    /// Computes the next billing date on or after `referenceDate`'s start of day.
    public func nextBillingDate(
        for subscription: Subscription,
        from referenceDate: Date = Date(),
        calendar: Calendar = .isoMonday
    ) -> Date? {
        guard subscription.isActive, !subscription.isDeleted else { return nil }

        let refDay = calendar.startOfDay(for: referenceDate)
        let startDay = calendar.startOfDay(for: subscription.startDate)
        if startDay >= refDay {
            return startDay
        }

        let refComps = calendar.dateComponents([.year, .month], from: refDay)
        guard let refYear = refComps.year, let refMonth = refComps.month else { return nil }

        switch subscription.cycle {
        case .monthly:
            // Check current month first, then next month.
            for monthOffset in 0...1 {
                guard let candidateMonthDate = calendar.date(
                    byAdding: .month,
                    value: monthOffset,
                    to: calendar.date(from: DateComponents(year: refYear, month: refMonth, day: 1))!
                ) else { continue }
                let cComps = calendar.dateComponents([.year, .month], from: candidateMonthDate)
                if let y = cComps.year, let m = cComps.month,
                   let d = billingDay(for: subscription, inYear: y, month: m, calendar: calendar),
                   let candidate = calendar.date(from: DateComponents(year: y, month: m, day: d)),
                   candidate >= refDay {
                    return candidate
                }
            }
            return nil

        case .yearly:
            let startMonth = calendar.component(.month, from: subscription.startDate)
            for yearOffset in 0...1 {
                let y = refYear + yearOffset
                if let d = billingDay(for: subscription, inYear: y, month: startMonth, calendar: calendar),
                   let candidate = calendar.date(from: DateComponents(year: y, month: startMonth, day: d)),
                   candidate >= refDay {
                    return candidate
                }
            }
            return nil
        }
    }

    /// Returns whole days until the next billing date (`0` = today, `1` = tomorrow, etc.).
    public func daysUntilNextBilling(
        for subscription: Subscription,
        from referenceDate: Date = Date(),
        calendar: Calendar = .isoMonday
    ) -> Int? {
        guard let next = nextBillingDate(for: subscription, from: referenceDate, calendar: calendar) else {
            return nil
        }
        let startRef = calendar.startOfDay(for: referenceDate)
        let startNext = calendar.startOfDay(for: next)
        return calendar.dateComponents([.day], from: startRef, to: startNext).day
    }

    /// Computes summary metrics for a given displayed month.
    public func monthSummary(
        for monthDate: Date,
        subscriptions: [Subscription],
        settings: AppSettings,
        calendar: Calendar = .isoMonday
    ) -> MonthSummary {
        let monthComps = calendar.dateComponents([.year, .month], from: monthDate)
        let year = monthComps.year ?? 2026
        let month = monthComps.month ?? 1

        let active = subscriptions.filter { $0.isActive && !$0.isDeleted }
        var normalizedMonthlyTotal = 0.0
        var dueThisMonthTotal = 0.0
        var newThisMonthCount = 0
        var monthlyCount = 0
        var yearlyCount = 0

        for sub in active {
            let converted = converter.convert(
                amount: sub.amount,
                from: sub.currency,
                to: settings.baseCurrency,
                settings: settings
            )

            normalizedMonthlyTotal += converted / sub.cycle.monthlyDivisor

            switch sub.cycle {
            case .monthly: monthlyCount += 1
            case .yearly: yearlyCount += 1
            }

            let startComps = calendar.dateComponents([.year, .month], from: sub.startDate)
            if startComps.year == year && startComps.month == month {
                newThisMonthCount += 1
            }

            if billingDay(for: sub, inYear: year, month: month, calendar: calendar) != nil {
                dueThisMonthTotal += converted
            }
        }

        return MonthSummary(
            totalActiveSubscriptions: active.count,
            newThisMonthCount: newThisMonthCount,
            normalizedMonthlyTotal: normalizedMonthlyTotal,
            dueThisMonthTotal: dueThisMonthTotal,
            yearlyTotal: normalizedMonthlyTotal * 12.0,
            monthlyCount: monthlyCount,
            yearlyCount: yearlyCount
        )
    }
}
