import Foundation

public struct CurrencyConverter: Sendable {
    public init() {}

    /// Converts `amount` from `source` currency to `target` currency using `settings.exchangeRatesPerUSD`.
    public func convert(
        amount: Double,
        from source: CurrencyCode,
        to target: CurrencyCode,
        settings: AppSettings
    ) -> Double {
        if source == target {
            return amount
        }
        let sourcePerUSD = settings.ratePerUSD(for: source)
        let targetPerUSD = settings.ratePerUSD(for: target)
        guard sourcePerUSD > 0, targetPerUSD > 0 else { return amount }
        let inUSD = amount / sourcePerUSD
        return inUSD * targetPerUSD
    }

    /// Formats an amount with its currency symbol and proper decimal precision.
    public func format(amount: Double, currency: CurrencyCode) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = currency.fractionDigits
        formatter.maximumFractionDigits = currency.fractionDigits
        formatter.groupingSeparator = ","
        let formatted = formatter.string(from: NSNumber(value: amount)) ?? String(format: "%.\(currency.fractionDigits)f", amount)
        return "\(currency.symbol)\(formatted)"
    }
}
