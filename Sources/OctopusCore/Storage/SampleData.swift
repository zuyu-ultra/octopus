import Foundation

public enum SampleData {
    /// Creates a realistic starter dataset inspired by the reference calendar mockup.
    public static func makeDemoSubscriptions(
        referenceDate: Date = Date(),
        calendar: Calendar = .isoMonday
    ) -> [Subscription] {
        let comps = calendar.dateComponents([.year, .month], from: referenceDate)
        let year = comps.year ?? 2026
        let month = comps.month ?? 11

        func date(day: Int, monthsAgo: Int = 0) -> Date {
            let base = calendar.date(from: DateComponents(year: year, month: month, day: 1)) ?? referenceDate
            let shifted = calendar.date(byAdding: .month, value: -monthsAgo, to: base) ?? base
            let sComps = calendar.dateComponents([.year, .month], from: shifted)
            let range = calendar.range(of: .day, in: .month, for: shifted)
            let clampedDay = min(day, (range?.upperBound ?? 29) - 1)
            return calendar.date(from: DateComponents(year: sComps.year, month: sComps.month, day: clampedDay)) ?? referenceDate
        }

        return [
            Subscription(
                name: "Netflix",
                amount: 15.49,
                currency: .usd,
                cycle: .monthly,
                startDate: date(day: 2, monthsAgo: 3),
                icon: .brand("netflix", tintHex: "#E50914"),
                notes: "标准无广告套餐"
            ),
            Subscription(
                name: "Claude Pro",
                amount: 20.00,
                currency: .usd,
                cycle: .monthly,
                startDate: date(day: 4, monthsAgo: 0),
                icon: .brand("claude", tintHex: "#D97757"),
                notes: "AI 编程与写作助手"
            ),
            Subscription(
                name: "Adobe Creative Cloud",
                amount: 54.99,
                currency: .usd,
                cycle: .monthly,
                startDate: date(day: 7, monthsAgo: 5),
                icon: .brand("adobe", tintHex: "#FF0000"),
                notes: "全套设计工具"
            ),
            Subscription(
                name: "iCloud+ 2TB",
                amount: 68.00,
                currency: .cny,
                cycle: .monthly,
                startDate: date(day: 12, monthsAgo: 8),
                icon: .brand("apple", tintHex: "#111827"),
                notes: "家庭共享云存储"
            ),
            Subscription(
                name: "Cursor Pro",
                amount: 20.00,
                currency: .usd,
                cycle: .monthly,
                startDate: date(day: 15, monthsAgo: 0),
                icon: .brand("cursor", tintHex: "#1F2937"),
                notes: "AI IDE 订阅"
            ),
            Subscription(
                name: "ChatGPT Plus",
                amount: 20.00,
                currency: .usd,
                cycle: .monthly,
                startDate: date(day: 20, monthsAgo: 2),
                icon: .brand("openai", tintHex: "#10A37F"),
                notes: "日常问答与研究"
            ),
            Subscription(
                name: "Slack Pro",
                amount: 87.00,
                currency: .usd,
                cycle: .yearly,
                startDate: date(day: 25, monthsAgo: 0),
                icon: .brand("slack", tintHex: "#4A154B"),
                notes: "团队协作年付"
            ),
            Subscription(
                name: "Figma Professional",
                amount: 15.00,
                currency: .usd,
                cycle: .monthly,
                startDate: date(day: 28, monthsAgo: 4),
                icon: .brand("figma", tintHex: "#A259FF"),
                notes: "UI 设计协作"
            )
        ]
    }
}
