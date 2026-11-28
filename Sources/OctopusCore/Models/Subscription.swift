import Foundation

public enum BillingCycle: String, Codable, CaseIterable, Sendable, Identifiable {
    case monthly
    case quarterly
    case yearly
    case oneTime

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .monthly: return "按月"
        case .quarterly: return "按季"
        case .yearly: return "按年"
        case .oneTime: return "一次性"
        }
    }

    public var englishLabel: String {
        switch self {
        case .monthly: return "MONTHLY"
        case .quarterly: return "QUARTERLY"
        case .yearly: return "YEARLY"
        case .oneTime: return "ONE-TIME"
        }
    }

    /// Divisor used to normalize recurring subscriptions into a monthly equivalent.
    /// Returns `nil` for `.oneTime` since it does not recur monthly.
    public var monthlyDivisor: Double? {
        switch self {
        case .monthly: return 1.0
        case .quarterly: return 3.0
        case .yearly: return 12.0
        case .oneTime: return nil
        }
    }

    public var isRecurring: Bool {
        self != .oneTime
    }
}

public enum CurrencyCode: String, Codable, CaseIterable, Sendable, Identifiable {
    case cny = "CNY"
    case usd = "USD"
    case hkd = "HKD"
    case eur = "EUR"
    case jpy = "JPY"
    case gbp = "GBP"
    case twd = "TWD"
    case sgd = "SGD"

    public var id: String { rawValue }

    public var symbol: String {
        switch self {
        case .cny: return "¥"
        case .usd: return "$"
        case .hkd: return "HK$"
        case .eur: return "€"
        case .jpy: return "JP¥"
        case .gbp: return "£"
        case .twd: return "NT$"
        case .sgd: return "S$"
        }
    }

    public var displayName: String {
        switch self {
        case .cny: return "人民币 (CNY)"
        case .usd: return "美元 (USD)"
        case .hkd: return "港币 (HKD)"
        case .eur: return "欧元 (EUR)"
        case .jpy: return "日元 (JPY)"
        case .gbp: return "英镑 (GBP)"
        case .twd: return "新台币 (TWD)"
        case .sgd: return "新加坡元 (SGD)"
        }
    }

    /// Default units per 1 USD.
    public var defaultRatePerUSD: Double {
        switch self {
        case .usd: return 1.0
        case .cny: return 7.25
        case .hkd: return 7.78
        case .eur: return 0.92
        case .jpy: return 154.0
        case .gbp: return 0.79
        case .twd: return 32.5
        case .sgd: return 1.34
        }
    }

    public var fractionDigits: Int {
        switch self {
        case .jpy: return 0
        default: return 2
        }
    }
}

public enum IconKind: String, Codable, Sendable, Equatable, Hashable {
    case brand
    case favicon
    case emoji
    case sfSymbol
}

public struct IconSpec: Codable, Sendable, Equatable, Hashable {
    public var kind: IconKind
    public var value: String
    public var tintHex: String

    public init(kind: IconKind, value: String, tintHex: String = "#F97316") {
        self.kind = kind
        self.value = value
        self.tintHex = tintHex
    }

    public static func brand(_ id: String, tintHex: String) -> IconSpec {
        IconSpec(kind: .brand, value: id, tintHex: tintHex)
    }

    public static func favicon(_ domain: String, tintHex: String = "#6366F1") -> IconSpec {
        IconSpec(kind: .favicon, value: domain, tintHex: tintHex)
    }

    public static func emoji(_ emoji: String, tintHex: String = "#F97316") -> IconSpec {
        IconSpec(kind: .emoji, value: emoji, tintHex: tintHex)
    }

    public static func sfSymbol(_ symbol: String, tintHex: String = "#3B82F6") -> IconSpec {
        IconSpec(kind: .sfSymbol, value: symbol, tintHex: tintHex)
    }
}

public struct Subscription: Codable, Identifiable, Sendable, Equatable, Hashable {
    public var id: UUID
    public var name: String
    public var amount: Double
    public var currency: CurrencyCode
    public var cycle: BillingCycle
    public var startDate: Date
    public var icon: IconSpec
    public var reminderDaysBefore: Int?
    public var notes: String
    public var isActive: Bool
    public var createdAt: Date
    public var updatedAt: Date
    public var deletedAt: Date?

    public init(
        id: UUID = UUID(),
        name: String,
        amount: Double,
        currency: CurrencyCode = .cny,
        cycle: BillingCycle = .monthly,
        startDate: Date = Date(),
        icon: IconSpec = .sfSymbol("creditcard.fill", tintHex: "#F97316"),
        reminderDaysBefore: Int? = nil,
        notes: String = "",
        isActive: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        deletedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.amount = amount
        self.currency = currency
        self.cycle = cycle
        self.startDate = startDate
        self.icon = icon
        self.reminderDaysBefore = reminderDaysBefore
        self.notes = notes
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.deletedAt = deletedAt
    }

    public var isDeleted: Bool {
        deletedAt != nil
    }
}
