import Foundation

public enum AppAppearance: String, Codable, CaseIterable, Sendable, Identifiable {
    case system
    case light
    case dark

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .system: return "跟随系统"
        case .light: return "浅色"
        case .dark: return "深色"
        }
    }
}

public struct AppSettings: Codable, Sendable, Equatable {
    public var baseCurrency: CurrencyCode
    /// Exchange rates represented as units of currency per 1 USD.
    public var exchangeRatesPerUSD: [String: Double]
    public var appearance: AppAppearance
    public var notificationsEnabled: Bool
    public var defaultReminderDaysBefore: Int
    public var reminderHour: Int
    public var reminderMinute: Int
    public var iCloudSyncEnabled: Bool
    public var updatedAt: Date

    public init(
        baseCurrency: CurrencyCode = .cny,
        exchangeRatesPerUSD: [String: Double] = AppSettings.defaultRates,
        appearance: AppAppearance = .system,
        notificationsEnabled: Bool = true,
        defaultReminderDaysBefore: Int = 1,
        reminderHour: Int = 9,
        reminderMinute: Int = 0,
        iCloudSyncEnabled: Bool = false,
        updatedAt: Date = Date()
    ) {
        self.baseCurrency = baseCurrency
        self.exchangeRatesPerUSD = exchangeRatesPerUSD
        self.appearance = appearance
        self.notificationsEnabled = notificationsEnabled
        self.defaultReminderDaysBefore = defaultReminderDaysBefore
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
        self.iCloudSyncEnabled = iCloudSyncEnabled
        self.updatedAt = updatedAt
    }

    public static var defaultRates: [String: Double] {
        Dictionary(
            uniqueKeysWithValues: CurrencyCode.allCases.map { ($0.rawValue, $0.defaultRatePerUSD) }
        )
    }

    public func ratePerUSD(for currency: CurrencyCode) -> Double {
        if let custom = exchangeRatesPerUSD[currency.rawValue], custom > 0 {
            return custom
        }
        return currency.defaultRatePerUSD
    }
}
