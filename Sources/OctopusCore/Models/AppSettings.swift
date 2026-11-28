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
    public var language: AppLanguage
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
        language: AppLanguage = .system,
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
        self.language = language
        self.notificationsEnabled = notificationsEnabled
        self.defaultReminderDaysBefore = defaultReminderDaysBefore
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
        self.iCloudSyncEnabled = iCloudSyncEnabled
        self.updatedAt = updatedAt
    }

    private enum CodingKeys: String, CodingKey {
        case baseCurrency
        case exchangeRatesPerUSD
        case appearance
        case language
        case notificationsEnabled
        case defaultReminderDaysBefore
        case reminderHour
        case reminderMinute
        case iCloudSyncEnabled
        case updatedAt
    }

    /// Backwards-compatible decoding so existing `data.json` files without `language` still load cleanly.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.baseCurrency = try c.decodeIfPresent(CurrencyCode.self, forKey: .baseCurrency) ?? .cny
        self.exchangeRatesPerUSD = try c.decodeIfPresent([String: Double].self, forKey: .exchangeRatesPerUSD) ?? AppSettings.defaultRates
        self.appearance = try c.decodeIfPresent(AppAppearance.self, forKey: .appearance) ?? .system
        self.language = try c.decodeIfPresent(AppLanguage.self, forKey: .language) ?? .system
        self.notificationsEnabled = try c.decodeIfPresent(Bool.self, forKey: .notificationsEnabled) ?? true
        self.defaultReminderDaysBefore = try c.decodeIfPresent(Int.self, forKey: .defaultReminderDaysBefore) ?? 1
        self.reminderHour = try c.decodeIfPresent(Int.self, forKey: .reminderHour) ?? 9
        self.reminderMinute = try c.decodeIfPresent(Int.self, forKey: .reminderMinute) ?? 0
        self.iCloudSyncEnabled = try c.decodeIfPresent(Bool.self, forKey: .iCloudSyncEnabled) ?? false
        self.updatedAt = try c.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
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
