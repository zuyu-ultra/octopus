import Foundation

public struct UpcomingRenewal: Identifiable, Sendable, Equatable {
    public var id: UUID { subscription.id }
    public let subscription: Subscription
    public let nextBillingDate: Date
    public let daysUntil: Int
    public let convertedAmount: Double

    public init(
        subscription: Subscription,
        nextBillingDate: Date,
        daysUntil: Int,
        convertedAmount: Double
    ) {
        self.subscription = subscription
        self.nextBillingDate = nextBillingDate
        self.daysUntil = daysUntil
        self.convertedAmount = convertedAmount
    }
}

public struct SpendInsights: Sendable, Equatable {
    public let upcomingRenewals: [UpcomingRenewal]
    public let normalizedMonthlyTotal: Double
    public let yearlyTotal: Double
    public let monthlyCycleSpend: Double
    public let yearlyCycleMonthlyEquivalent: Double
    public let activeCount: Int

    public init(
        upcomingRenewals: [UpcomingRenewal],
        normalizedMonthlyTotal: Double,
        yearlyTotal: Double,
        monthlyCycleSpend: Double,
        yearlyCycleMonthlyEquivalent: Double,
        activeCount: Int
    ) {
        self.upcomingRenewals = upcomingRenewals
        self.normalizedMonthlyTotal = normalizedMonthlyTotal
        self.yearlyTotal = yearlyTotal
        self.monthlyCycleSpend = monthlyCycleSpend
        self.yearlyCycleMonthlyEquivalent = yearlyCycleMonthlyEquivalent
        self.activeCount = activeCount
    }

    public var monthlyShareRatio: Double {
        guard normalizedMonthlyTotal > 0 else { return 0 }
        return min(max(monthlyCycleSpend / normalizedMonthlyTotal, 0), 1)
    }
}

public struct InsightsEngine: Sendable {
    private let calendarEngine = BillingCalendarEngine()
    private let converter = CurrencyConverter()

    public init() {}

    public func computeInsights(
        subscriptions: [Subscription],
        settings: AppSettings,
        referenceDate: Date = Date(),
        horizonDays: Int = 30,
        calendar: Calendar = .isoMonday
    ) -> SpendInsights {
        let active = subscriptions.filter { $0.isActive && !$0.isDeleted }
        var monthlyCycleSpend = 0.0
        var yearlyCycleMonthlyEq = 0.0
        var upcoming: [UpcomingRenewal] = []

        for sub in active {
            let converted = converter.convert(
                amount: sub.amount,
                from: sub.currency,
                to: settings.baseCurrency,
                settings: settings
            )

            switch sub.cycle {
            case .monthly:
                monthlyCycleSpend += converted
            case .quarterly:
                yearlyCycleMonthlyEq += converted / 3.0
            case .yearly:
                yearlyCycleMonthlyEq += converted / 12.0
            case .oneTime:
                break
            }

            if let nextDate = calendarEngine.nextBillingDate(for: sub, from: referenceDate, calendar: calendar),
               let days = calendarEngine.daysUntilNextBilling(for: sub, from: referenceDate, calendar: calendar),
               days <= horizonDays {
                upcoming.append(
                    UpcomingRenewal(
                        subscription: sub,
                        nextBillingDate: nextDate,
                        daysUntil: days,
                        convertedAmount: converted
                    )
                )
            }
        }

        upcoming.sort {
            if $0.daysUntil != $1.daysUntil {
                return $0.daysUntil < $1.daysUntil
            }
            return $0.subscription.name.localizedCaseInsensitiveCompare($1.subscription.name) == .orderedAscending
        }

        let normalizedMonthly = monthlyCycleSpend + yearlyCycleMonthlyEq
        return SpendInsights(
            upcomingRenewals: upcoming,
            normalizedMonthlyTotal: normalizedMonthly,
            yearlyTotal: normalizedMonthly * 12.0,
            monthlyCycleSpend: monthlyCycleSpend,
            yearlyCycleMonthlyEquivalent: yearlyCycleMonthlyEq,
            activeCount: active.count
        )
    }
}

public enum BackupImportMode: Sendable {
    case merge
    case replace
}

public enum BackupCodec {
    public static func encode(_ snapshot: OctopusDataSnapshot) throws -> Data {
        try LocalPersistence.makeEncoder().encode(snapshot)
    }

    public static func decode(_ data: Data) throws -> OctopusDataSnapshot {
        try LocalPersistence.makeDecoder().decode(OctopusDataSnapshot.self, from: data)
    }

    public static func applyImport(
        current: OctopusDataSnapshot,
        imported: OctopusDataSnapshot,
        mode: BackupImportMode
    ) -> OctopusDataSnapshot {
        switch mode {
        case .replace:
            return OctopusDataSnapshot(
                schemaVersion: max(current.schemaVersion, imported.schemaVersion),
                subscriptions: imported.subscriptions,
                settings: imported.settings,
                exportedAt: Date()
            )
        case .merge:
            var byId: [UUID: Subscription] = Dictionary(uniqueKeysWithValues: current.subscriptions.map { ($0.id, $0) })
            for sub in imported.subscriptions {
                if let existing = byId[sub.id] {
                    if sub.updatedAt >= existing.updatedAt {
                        byId[sub.id] = sub
                    }
                } else {
                    byId[sub.id] = sub
                }
            }
            let mergedSubs = Array(byId.values).sorted { $0.createdAt < $1.createdAt }
            let mergedSettings = imported.settings.updatedAt > current.settings.updatedAt ? imported.settings : current.settings
            return OctopusDataSnapshot(
                schemaVersion: max(current.schemaVersion, imported.schemaVersion),
                subscriptions: mergedSubs,
                settings: mergedSettings,
                exportedAt: Date()
            )
        }
    }
}
