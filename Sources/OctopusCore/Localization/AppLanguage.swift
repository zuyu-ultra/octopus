import Foundation

public enum AppLanguage: String, Codable, CaseIterable, Sendable, Identifiable {
    case system
    case en
    case zhHans = "zh-Hans"
    case ja

    public var id: String { rawValue }

    public var nativeDisplayName: String {
        switch self {
        case .system: return "System"
        case .en: return "English"
        case .zhHans: return "简体中文"
        case .ja: return "日本語"
        }
    }

    public func resolved(preferredLanguages: [String] = Locale.preferredLanguages) -> ResolvedLanguage {
        switch self {
        case .en: return .en
        case .zhHans: return .zhHans
        case .ja: return .ja
        case .system:
            for code in preferredLanguages {
                let lower = code.lowercased()
                if lower.hasPrefix("zh") { return .zhHans }
                if lower.hasPrefix("ja") { return .ja }
                if lower.hasPrefix("en") { return .en }
            }
            return .en
        }
    }
}

public enum ResolvedLanguage: String, Sendable, Equatable {
    case en
    case zhHans
    case ja

    public var localeIdentifier: String {
        switch self {
        case .en: return "en_US"
        case .zhHans: return "zh_CN"
        case .ja: return "ja_JP"
        }
    }
}

public struct L10n: Sendable {
    public let lang: ResolvedLanguage

    public init(language: ResolvedLanguage) {
        self.lang = language
    }

    public init(appLanguage: AppLanguage) {
        self.lang = appLanguage.resolved()
    }

    private func t(en: String, zh: String, ja: String) -> String {
        switch lang {
        case .en: return en
        case .zhHans: return zh
        case .ja: return ja
        }
    }

    // MARK: - General & Navigation

    public var calendarBack: String { t(en: "Calendar", zh: "日历", ja: "カレンダー") }
    public var today: String { t(en: "Today", zh: "今天", ja: "今日") }
    public var previousMonth: String { t(en: "Previous month", zh: "上个月", ja: "前月") }
    public var nextMonth: String { t(en: "Next month", zh: "下个月", ja: "翌月") }
    public var addSubscription: String { t(en: "Add Subscription", zh: "新增订阅", ja: "サブスク追加") }
    public var editSubscription: String { t(en: "Edit Subscription", zh: "编辑订阅", ja: "サブスク編集") }
    public var cancel: String { t(en: "Cancel", zh: "取消", ja: "キャンセル") }
    public var save: String { t(en: "Save", zh: "保存", ja: "保存") }
    public var edit: String { t(en: "Edit", zh: "编辑", ja: "編集") }
    public var delete: String { t(en: "Delete", zh: "删除", ja: "削除") }
    public var quitApp: String { t(en: "Quit Octopus", zh: "退出 Octopus", ja: "Octopus を終了") }

    // MARK: - Calendar

    public var weekdays: [String] {
        switch lang {
        case .en: return ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]
        case .zhHans: return ["一", "二", "三", "四", "五", "六", "日"]
        case .ja: return ["月", "火", "水", "木", "金", "土", "日"]
        }
    }

    public var monthlyLegend: String { t(en: "MONTHLY", zh: "按月", ja: "月額") }
    public var quarterlyLegend: String { t(en: "QUARTERLY", zh: "按季", ja: "四半期") }
    public var yearlyLegend: String { t(en: "YEARLY", zh: "按年", ja: "年額") }
    public var oneTimeLegend: String { t(en: "ONCE", zh: "一次", ja: "単発") }
    public var subscriptionsLabel: String { t(en: "SUBS", zh: "项订阅", ja: "件") }
    public var newLabel: String { t(en: "NEW", zh: "新增", ja: "新規") }
    public var monthlyTotalLabel: String { t(en: "MONTHLY TOTAL:", zh: "月均总计:", ja: "月間合計:") }

    public var moreAndSettings: String { t(en: "More & Settings", zh: "更多与设置", ja: "設定とその他") }
    public var preferencesAndRates: String { t(en: "Preferences & Rates...", zh: "偏好设置与汇率...", ja: "環境設定と為替...") }
    public var searchAndFilter: String { t(en: "Search & Filter", zh: "搜索与筛选", ja: "検索とフィルター") }
    public var importAndExport: String { t(en: "Import / Export", zh: "导入 / 导出", ja: "インポート / エクスポート") }
    public var upcomingAndInsights: String { t(en: "Upcoming & Insights", zh: "即将到期与洞察", ja: "更新予定と分析") }

    public func switchAppearanceMenu(_ current: AppAppearance) -> String {
        t(
            en: "Appearance (\(appearanceName(current)))",
            zh: "切换外观（当前：\(appearanceName(current))）",
            ja: "外観切替（現在：\(appearanceName(current))）"
        )
    }

    public func spendOverviewTitle(_ code: CurrencyCode) -> String {
        t(en: "Overview (\(code.rawValue))", zh: "费用概览（主币种 \(code.rawValue)）", ja: "支出概要（\(code.rawValue)）")
    }

    public var monthlyNormalized: String { t(en: "Monthly avg", zh: "月均折算", ja: "月平均") }
    public var dueThisMonth: String { t(en: "Due this month", zh: "本月实际应付", ja: "今月の支払額") }
    public var estimatedYearly: String { t(en: "Estimated yearly", zh: "预计全年总计", ja: "年間予想合計") }

    public func monthTitle(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: lang.localeIdentifier)
        switch lang {
        case .en: formatter.dateFormat = "MMMM, yyyy"
        case .zhHans: formatter.dateFormat = "yyyy年M月"
        case .ja: formatter.dateFormat = "yyyy年M月"
        }
        return formatter.string(from: date)
    }

    public func dayDetailTitle(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: lang.localeIdentifier)
        switch lang {
        case .en: formatter.dateFormat = "EEE, MMM d, yyyy"
        case .zhHans: formatter.dateFormat = "yyyy年M月d日 EEEE"
        case .ja: formatter.dateFormat = "yyyy年M月d日 (E)"
        }
        return formatter.string(from: date)
    }

    public func shortMonthDay(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: lang.localeIdentifier)
        switch lang {
        case .en: formatter.dateFormat = "MMM d"
        case .zhHans: formatter.dateFormat = "M月d日"
        case .ja: formatter.dateFormat = "M月d日"
        }
        return formatter.string(from: date)
    }

    // MARK: - Domain Enum Labels

    public func cycleName(_ cycle: BillingCycle) -> String {
        switch cycle {
        case .monthly: return t(en: "Monthly", zh: "按月", ja: "月額")
        case .quarterly: return t(en: "Quarterly", zh: "按季", ja: "四半期")
        case .yearly: return t(en: "Yearly", zh: "按年", ja: "年額")
        case .oneTime: return t(en: "One-time", zh: "一次性", ja: "単発")
        }
    }

    public func appearanceName(_ appearance: AppAppearance) -> String {
        switch appearance {
        case .system: return t(en: "System", zh: "跟随系统", ja: "システム")
        case .light: return t(en: "Light", zh: "浅色", ja: "ライト")
        case .dark: return t(en: "Dark", zh: "深色", ja: "ダーク")
        }
    }

    public func languageName(_ language: AppLanguage) -> String {
        switch language {
        case .system: return t(en: "System", zh: "跟随系统", ja: "システム")
        case .en: return "English"
        case .zhHans: return "简体中文"
        case .ja: return "日本語"
        }
    }

    public func currencyName(_ code: CurrencyCode) -> String {
        switch code {
        case .cny: return t(en: "CNY (¥)", zh: "人民币 (CNY)", ja: "人民元 (CNY)")
        case .usd: return t(en: "USD ($)", zh: "美元 (USD)", ja: "米ドル (USD)")
        case .hkd: return t(en: "HKD (HK$)", zh: "港币 (HKD)", ja: "香港ドル (HKD)")
        case .eur: return t(en: "EUR (€)", zh: "欧元 (EUR)", ja: "ユーロ (EUR)")
        case .jpy: return t(en: "JPY (¥)", zh: "日元 (JPY)", ja: "日本円 (JPY)")
        case .gbp: return t(en: "GBP (£)", zh: "英镑 (GBP)", ja: "英ポンド (GBP)")
        case .twd: return t(en: "TWD (NT$)", zh: "新台币 (TWD)", ja: "台湾ドル (TWD)")
        case .sgd: return t(en: "SGD (S$)", zh: "新加坡元 (SGD)", ja: "シンガポールドル (SGD)")
        }
    }

    // MARK: - Day Detail

    public var noSubscriptionsOnDay: String { t(en: "No renewals on this day", zh: "当天没有到期的会员订阅", ja: "この日に更新予定のサブスクはありません") }
    public var addOnThisDay: String { t(en: "Add subscription on this day", zh: "在这一天添加订阅", ja: "この日にサブスクを追加") }
    public var addOnThisDayTooltip: String { t(en: "Add on this day", zh: "在这一天新增订阅", ja: "この日に追加") }

    public func daysUntilRenewal(_ days: Int) -> String {
        if days == 0 {
            return t(en: "Renews today", zh: "今天扣费/刷新", ja: "本日更新")
        }
        return t(en: "Renews in \(days)d", zh: "距下次刷新还有 \(days) 天", ja: "次回更新まであと \(days) 日")
    }

    // MARK: - Editor

    public var quickTemplates: String { t(en: "Quick templates", zh: "常见会员一键填充", ja: "テンプレートから入力") }
    public var namePlaceholder: String { t(en: "Service name (e.g. Claude Pro)", zh: "会员名称（如 Claude Pro / B站）", ja: "サービス名（例：Claude Pro）") }
    public var amountPlaceholder: String { t(en: "Amount", zh: "金额", ja: "金額") }
    public var billingDateLabel: String { t(en: "Billing date", zh: "首次 / 续费日期", ja: "請求・更新日") }
    public var reminderLabel: String { t(en: "Reminder", zh: "到期提醒", ja: "リマインダー") }
    public func followGlobalReminder(_ days: Int) -> String {
        t(en: "Default (\(days)d ahead)", zh: "跟随全局（提前 \(days) 天）", ja: "デフォルト（\(days)日前）")
    }
    public var remindSameDay: String { t(en: "Same day", zh: "当天提醒", ja: "当日") }
    public func remindDaysBefore(_ days: Int) -> String {
        t(en: "\(days)d before", zh: "提前 \(days) 天", ja: "\(days)日前")
    }
    public var remindOff: String { t(en: "Muted", zh: "不提醒", ja: "通知オフ") }
    public var iconStyleLabel: String { t(en: "Icon", zh: "图标样式", ja: "アイコン") }
    public var iconTabBrand: String { t(en: "Brand", zh: "品牌", ja: "ブランド") }
    public var iconTabDomain: String { t(en: "Domain", zh: "域名", ja: "ドメイン") }
    public var iconTabEmoji: String { t(en: "Emoji", zh: "Emoji", ja: "絵文字") }
    public var iconTabSymbol: String { t(en: "Symbol", zh: "图标", ja: "記号") }
    public var domainPlaceholder: String { t(en: "Domain (e.g. linear.app)", zh: "输入域名，例如 bilibili.com", ja: "ドメイン（例：linear.app）") }
    public var fetchIcon: String { t(en: "Fetch", zh: "拉取", ja: "取得") }
    public var fetchingIcon: String { t(en: "Loading...", zh: "拉取中...", ja: "取得中...") }
    public var notesLabel: String { t(en: "Notes (optional)", zh: "备注（可选）", ja: "メモ（任意）") }
    public var notesPlaceholder: String { t(en: "e.g. Family plan / Card ending 4242", zh: "如：家庭组 / 信用卡自动扣费", ja: "例：ファミリープラン / カード自動決済") }
    public var deleteThisSubscription: String { t(en: "Delete subscription", zh: "删除此订阅", ja: "このサブスクを削除") }
    public var errorEmptyName: String { t(en: "Please enter a name", zh: "请输入会员名称", ja: "サービス名を入力してください") }
    public var errorInvalidAmount: String { t(en: "Please enter a valid amount", zh: "请输入有效的金额数字", ja: "有効な金額を入力してください") }

    // MARK: - Search

    public func allSubscriptionsTitle(_ count: Int) -> String {
        t(en: "Subscriptions (\(count))", zh: "全部订阅（\(count)）", ja: "サブスク一覧（\(count)）")
    }
    public var searchPlaceholder: String { t(en: "Search name or notes...", zh: "搜索会员名称或备注...", ja: "名前やメモを検索...") }
    public var filterAll: String { t(en: "All", zh: "全部", ja: "すべて") }
    public var allCurrencies: String { t(en: "All", zh: "全部币种", ja: "全通貨") }
    public var noMatchingSubscriptions: String { t(en: "No matching subscriptions", zh: "没有匹配的订阅记录", ja: "一致するサブスクがありません") }
    public var locateInCalendar: String { t(en: "Show in calendar", zh: "在日历中定位", ja: "カレンダーで表示") }

    // MARK: - Insights

    public var insightsTitle: String { t(en: "Upcoming & Insights", zh: "即将到期与花费洞察", ja: "更新予定と分析") }
    public var monthlySpendCard: String { t(en: "Monthly avg", zh: "月均折算支出", ja: "月平均支出") }
    public func activeCountSubtitle(_ count: Int) -> String {
        t(en: "\(count) active", zh: "共 \(count) 个活跃订阅", ja: "有効 \(count) 件")
    }
    public var yearlySpendCard: String { t(en: "Yearly est.", zh: "预计全年支出", ja: "年間予想支出") }
    public func baseCurrencySubtitle(_ code: CurrencyCode) -> String {
        t(en: "Base \(code.rawValue)", zh: "主币种 \(code.rawValue)", ja: "基準通貨 \(code.rawValue)")
    }
    public var cycleBreakdown: String { t(en: "Cycle split", zh: "周期支出占比", ja: "周期別の割合") }
    public func cycleShareText(monthlyPct: Int, yearlyPct: Int) -> String {
        t(en: "Monthly \(monthlyPct)% · Yearly \(yearlyPct)%", zh: "按月 \(monthlyPct)% · 按年 \(yearlyPct)%", ja: "月額 \(monthlyPct)% · 年額 \(yearlyPct)%")
    }
    public var upcoming30Days: String { t(en: "Next 30 days", zh: "未来 30 天即将扣费 / 刷新", ja: "今後30日間の更新予定") }
    public var noUpcoming30Days: String { t(en: "No renewals in the next 30 days", zh: "未来 30 天内暂无即将到期的订阅", ja: "今後30日間の更新予定はありません") }
    public func countdownBadge(_ days: Int) -> String {
        if days == 0 { return t(en: "Today", zh: "今天", ja: "今日") }
        return t(en: "in \(days)d", zh: "\(days) 天后", ja: "\(days)日後")
    }

    // MARK: - Settings

    public var settingsTitle: String { t(en: "Settings", zh: "设置", ja: "設定") }
    public var settingsTabGeneral: String { t(en: "General", zh: "通用", ja: "一般") }
    public var settingsTabCurrency: String { t(en: "Currency", zh: "币种与汇率", ja: "通貨・為替") }
    public var settingsTabSync: String { t(en: "Sync & Data", zh: "同步与备份", ja: "同期・データ") }
    public var sectionDisplay: String { t(en: "Display & Currency", zh: "显示与币种", ja: "表示と言語・通貨") }
    public var languageLabel: String { t(en: "Language", zh: "界面语言", ja: "言語") }
    public var appearanceLabel: String { t(en: "Appearance", zh: "外观模式", ja: "外観") }
    public var baseCurrencyLabel: String { t(en: "Base currency", zh: "主汇总币种", ja: "基準通貨") }

    public var sectionNotifications: String { t(en: "Reminders & System", zh: "到期提醒与系统集成", ja: "通知とシステム") }
    public var enableNotifications: String { t(en: "Renewal notifications", zh: "开启系统到期提醒通知", ja: "更新リマインダー通知") }
    public var advanceLabel: String { t(en: "Lead", zh: "提前", ja: "通知") }
    public var timeLabel: String { t(en: "At", zh: "时刻", ja: "時刻") }
    public var testBtn: String { t(en: "Test", zh: "测试", ja: "テスト") }
    public var launchAtLogin: String { t(en: "Launch Octopus at login", zh: "登录 macOS 时自动启动", ja: "ログイン時に自動起動") }

    public var sectionRates: String { t(en: "Exchange Rates (per 1 USD)", zh: "自定义汇率（相对 1 USD）", ja: "為替レート（1 USD あたり）") }
    public var resetDefaultRates: String { t(en: "Reset defaults", zh: "恢复默认汇率", ja: "デフォルトに戻す") }
    public var ratesResetDone: String { t(en: "Restored default exchange rates", zh: "已恢复默认参考汇率", ja: "デフォルトの為替レートに戻しました") }

    public var sectionICloud: String { t(en: "iCloud Sync", zh: "iCloud 跨设备同步", ja: "iCloud 同期") }
    public var enableICloud: String { t(en: "Sync via iCloud Drive", zh: "通过 iCloud Drive 同步订阅与汇率", ja: "iCloud Drive で同期する") }
    public var iCloudDesc: String { t(en: "Conflict-free merge across Macs", zh: "基于时间戳无冲突合并多台 Mac 数据", ja: "複数の Mac 間で競合なく自動マージ") }
    public var syncNow: String { t(en: "Sync now", zh: "立即同步", ja: "今すぐ同期") }
    public var syncing: String { t(en: "Syncing...", zh: "同步中...", ja: "同期中...") }
    public var statusOff: String { t(en: "Off", zh: "未开启", ja: "オフ") }
    public var statusPending: String { t(en: "Ready", zh: "等待同步", ja: "待機中") }
    public var statusSynced: String { t(en: "Synced", zh: "已同步", ja: "同期済み") }
    public func statusPrefix(_ status: String, lastTime: String?) -> String {
        if let lastTime {
            return t(en: "Status: \(status) (\(lastTime))", zh: "状态：\(status)（上次同步 \(lastTime)）", ja: "状態：\(status)（\(lastTime)）")
        }
        return t(en: "Status: \(status)", zh: "状态：\(status)", ja: "状態：\(status)")
    }

    public var sectionBackup: String { t(en: "Backup & Restore (JSON)", zh: "数据导入与导出（JSON）", ja: "バックアップと復元（JSON）") }
    public var exportJson: String { t(en: "Export", zh: "导出 JSON", ja: "書き出し") }
    public var mergeImport: String { t(en: "Merge", zh: "合并导入", ja: "マージ読込") }
    public var replaceImport: String { t(en: "Replace", zh: "覆盖导入", ja: "上書読込") }
    public var loadDemoData: String { t(en: "Load sample data", zh: "载入示例数据", ja: "サンプルを読込") }
    public var loadedDemoFeedback: String { t(en: "Loaded sample subscriptions", zh: "已载入示例订阅数据", ja: "サンプルデータを読み込みました") }
    public var exportPanelTitle: String { t(en: "Export Octopus Backup", zh: "导出 Octopus 订阅备份", ja: "Octopus バックアップを書き出す") }
    public var importMergeTitle: String { t(en: "Merge JSON Backup", zh: "选择要合并导入的 JSON 备份", ja: "マージする JSON を選択") }
    public var importReplaceTitle: String { t(en: "Replace from JSON Backup", zh: "选择要覆盖导入的 JSON 备份", ja: "上書きする JSON を選択") }
    public func exportedTo(_ filename: String) -> String {
        t(en: "Exported to \(filename)", zh: "已导出至 \(filename)", ja: "\(filename) に書き出しました")
    }
    public func importedCount(_ count: Int) -> String {
        t(en: "Imported (\(count) subscriptions)", zh: "导入成功（当前共 \(count) 条订阅）", ja: "読み込み完了（計 \(count) 件）")
    }
    public var importFailed: String { t(en: "Import failed: invalid JSON", zh: "导入失败：JSON 格式无效", ja: "読み込み失敗：無効な JSON です") }

    // MARK: - Notifications

    public func reminderNotificationTitle(_ name: String) -> String {
        t(en: "Renewal Reminder: \(name)", zh: "订阅到期提醒：\(name)", ja: "更新リマインダー：\(name)")
    }

    public func reminderNotificationBody(name: String, daysBefore: Int, price: String, cycle: BillingCycle) -> String {
        let cycleStr = cycleName(cycle)
        if daysBefore == 0 {
            return t(
                en: "\(name) renews today (\(price) / \(cycleStr)).",
                zh: "\(name) 将于今天扣费/刷新（\(price) / \(cycleStr)）。",
                ja: "\(name) は本日更新されます（\(price) / \(cycleStr)）。"
            )
        }
        return t(
            en: "\(name) renews in \(daysBefore) days (\(price) / \(cycleStr)).",
            zh: "\(name) 将于 \(daysBefore) 天后扣费/刷新（\(price) / \(cycleStr)）。",
            ja: "\(name) は \(daysBefore) 日後に更新されます（\(price) / \(cycleStr)）。"
        )
    }

    public var testNotificationTitle: String { t(en: "Octopus Test Notification", zh: "Octopus 订阅提醒测试", ja: "Octopus テスト通知") }
    public var testNotificationBody: String {
        t(
            en: "Notifications are working. You will be alerted before upcoming renewals.",
            zh: "通知工作正常！后续会在会员到期前按设定时间提醒你。",
            ja: "通知は正常に動作しています。更新前に設定した時刻にお知らせします。"
        )
    }
    public var testNotificationSent: String { t(en: "Test notification sent (arrives in 2s)", zh: "测试通知已发出（2 秒后到达）", ja: "テスト通知を送信しました（2秒後に届きます）") }
    public var notifAuthAuthorized: String { t(en: "Authorized", zh: "已授权", ja: "許可済み") }
    public var notifAuthDenied: String { t(en: "Denied in System Settings", zh: "已被系统拒绝（请在系统设置中开启）", ja: "システム設定で拒否されています") }
    public var notifAuthNotDetermined: String { t(en: "Not requested", zh: "尚未请求权限", ja: "未確認") }
    public var notifNeedsBundle: String { t(en: "Launch via Octopus.app to enable", zh: "需通过 Octopus.app 启动以启用", ja: "Octopus.app から起動して有効化") }
}
