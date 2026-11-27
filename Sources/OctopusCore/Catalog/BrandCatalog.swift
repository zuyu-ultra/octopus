import Foundation

public struct BrandTemplate: Identifiable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let defaultPrice: Double
    public let defaultCurrency: CurrencyCode
    public let defaultCycle: BillingCycle
    public let icon: IconSpec
    public let domain: String

    public init(
        id: String,
        name: String,
        defaultPrice: Double,
        defaultCurrency: CurrencyCode,
        defaultCycle: BillingCycle,
        icon: IconSpec,
        domain: String
    ) {
        self.id = id
        self.name = name
        self.defaultPrice = defaultPrice
        self.defaultCurrency = defaultCurrency
        self.defaultCycle = defaultCycle
        self.icon = icon
        self.domain = domain
    }
}

public enum BrandCatalog {
    public static let all: [BrandTemplate] = [
        BrandTemplate(id: "netflix", name: "Netflix", defaultPrice: 15.49, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("netflix", tintHex: "#E50914"), domain: "netflix.com"),
        BrandTemplate(id: "claude", name: "Claude Pro", defaultPrice: 20.0, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("claude", tintHex: "#D97757"), domain: "claude.ai"),
        BrandTemplate(id: "openai", name: "ChatGPT Plus", defaultPrice: 20.0, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("openai", tintHex: "#10A37F"), domain: "chatgpt.com"),
        BrandTemplate(id: "cursor", name: "Cursor Pro", defaultPrice: 20.0, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("cursor", tintHex: "#1F2937"), domain: "cursor.com"),
        BrandTemplate(id: "apple", name: "iCloud+", defaultPrice: 68.0, defaultCurrency: .cny, defaultCycle: .monthly, icon: .brand("apple", tintHex: "#18181B"), domain: "icloud.com"),
        BrandTemplate(id: "adobe", name: "Adobe CC", defaultPrice: 54.99, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("adobe", tintHex: "#FF0000"), domain: "adobe.com"),
        BrandTemplate(id: "figma", name: "Figma", defaultPrice: 15.0, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("figma", tintHex: "#A259FF"), domain: "figma.com"),
        BrandTemplate(id: "slack", name: "Slack", defaultPrice: 87.0, defaultCurrency: .usd, defaultCycle: .yearly, icon: .brand("slack", tintHex: "#4A154B"), domain: "slack.com"),
        BrandTemplate(id: "spotify", name: "Spotify", defaultPrice: 11.99, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("spotify", tintHex: "#1DB954"), domain: "spotify.com"),
        BrandTemplate(id: "youtube", name: "YouTube Premium", defaultPrice: 13.99, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("youtube", tintHex: "#FF0000"), domain: "youtube.com"),
        BrandTemplate(id: "github", name: "GitHub Copilot", defaultPrice: 10.0, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("github", tintHex: "#181717"), domain: "github.com"),
        BrandTemplate(id: "notion", name: "Notion Plus", defaultPrice: 10.0, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("notion", tintHex: "#111827"), domain: "notion.so"),
        BrandTemplate(id: "perplexity", name: "Perplexity Pro", defaultPrice: 20.0, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("perplexity", tintHex: "#20808D"), domain: "perplexity.ai"),
        BrandTemplate(id: "1password", name: "1Password", defaultPrice: 35.88, defaultCurrency: .usd, defaultCycle: .yearly, icon: .brand("1password", tintHex: "#0094F5"), domain: "1password.com"),
        BrandTemplate(id: "raycast", name: "Raycast Pro", defaultPrice: 8.0, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("raycast", tintHex: "#FF6363"), domain: "raycast.com"),
        BrandTemplate(id: "setapp", name: "Setapp", defaultPrice: 9.99, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("setapp", tintHex: "#E09F7D"), domain: "setapp.com"),
        BrandTemplate(id: "dropbox", name: "Dropbox Plus", defaultPrice: 119.88, defaultCurrency: .usd, defaultCycle: .yearly, icon: .brand("dropbox", tintHex: "#0061FF"), domain: "dropbox.com"),
        BrandTemplate(id: "microsoft", name: "Microsoft 365", defaultPrice: 398.0, defaultCurrency: .cny, defaultCycle: .yearly, icon: .brand("microsoft", tintHex: "#0078D4"), domain: "microsoft.com"),
        BrandTemplate(id: "linear", name: "Linear", defaultPrice: 8.0, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("linear", tintHex: "#5E6AD2"), domain: "linear.app"),
        BrandTemplate(id: "x", name: "X Premium", defaultPrice: 8.0, defaultCurrency: .usd, defaultCycle: .monthly, icon: .brand("x", tintHex: "#111827"), domain: "x.com"),
        // Popular Chinese services
        BrandTemplate(id: "bilibili", name: "B站大会员", defaultPrice: 25.0, defaultCurrency: .cny, defaultCycle: .monthly, icon: .brand("bilibili", tintHex: "#FB7299"), domain: "bilibili.com"),
        BrandTemplate(id: "netease", name: "网易云音乐", defaultPrice: 18.0, defaultCurrency: .cny, defaultCycle: .monthly, icon: .brand("netease", tintHex: "#C20C0C"), domain: "music.163.com"),
        BrandTemplate(id: "qqmusic", name: "QQ音乐绿钻", defaultPrice: 18.0, defaultCurrency: .cny, defaultCycle: .monthly, icon: .brand("qqmusic", tintHex: "#31C27C"), domain: "y.qq.com"),
        BrandTemplate(id: "iqiyi", name: "爱奇艺 VIP", defaultPrice: 25.0, defaultCurrency: .cny, defaultCycle: .monthly, icon: .brand("iqiyi", tintHex: "#00BE06"), domain: "iqiyi.com"),
        BrandTemplate(id: "tencentvideo", name: "腾讯视频 VIP", defaultPrice: 25.0, defaultCurrency: .cny, defaultCycle: .monthly, icon: .brand("tencentvideo", tintHex: "#FF6A00"), domain: "v.qq.com"),
        BrandTemplate(id: "wps", name: "WPS 超级会员", defaultPrice: 148.0, defaultCurrency: .cny, defaultCycle: .yearly, icon: .brand("wps", tintHex: "#E63946"), domain: "wps.cn"),
        BrandTemplate(id: "baidu", name: "百度网盘 SVIP", defaultPrice: 263.0, defaultCurrency: .cny, defaultCycle: .yearly, icon: .brand("baidu", tintHex: "#2932E1"), domain: "pan.baidu.com"),
        BrandTemplate(id: "jd", name: "京东 PLUS", defaultPrice: 99.0, defaultCurrency: .cny, defaultCycle: .yearly, icon: .brand("jd", tintHex: "#E1251B"), domain: "jd.com"),
        BrandTemplate(id: "taobao", name: "淘宝 88VIP", defaultPrice: 88.0, defaultCurrency: .cny, defaultCycle: .yearly, icon: .brand("taobao", tintHex: "#FF5000"), domain: "taobao.com")
    ]

    public static let commonEmojis: [String] = [
        "🎬", "🎵", "🤖", "☁️", "🎨", "💻", "📱", "🎮",
        "📚", "📰", "🔐", "⚡️", "🧠", "🛠️", "📦", "💎"
    ]

    public static let commonSFSymbols: [String] = [
        "creditcard.fill", "cloud.fill", "sparkles", "music.note",
        "tv.fill", "gamecontroller.fill", "book.fill", "lock.shield.fill",
        "terminal.fill", "paintbrush.fill", "globe", "bolt.fill",
        "brain.head.profile", "envelope.fill", "folder.fill", "star.fill"
    ]

    public static let presetColors: [String] = [
        "#F9632B", "#E50914", "#9B6BFF", "#3B82F6",
        "#10A37F", "#1DB954", "#EAB308", "#FB7299",
        "#0EA5E9", "#1F2937"
    ]

    public static func normalizeDomain(_ raw: String) -> String {
        var trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if trimmed.isEmpty { return "" }
        if !trimmed.contains("://") {
            trimmed = "https://\(trimmed)"
        }
        if let url = URL(string: trimmed), let host = url.host, !host.isEmpty {
            return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
        }
        return raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}
