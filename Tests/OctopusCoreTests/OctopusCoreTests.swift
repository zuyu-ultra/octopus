import XCTest
@testable import OctopusCore

final class OctopusCoreTests: XCTestCase {
    private let calendar = Calendar.isoMonday
    private let engine = BillingCalendarEngine()
    private let converter = CurrencyConverter()

    private func makeDate(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    func testMonthlyEndOfMonthClampingAndLeapYear() {
        let sub = Subscription(
            name: "EndOfMonth",
            amount: 10,
            currency: .usd,
            cycle: .monthly,
            startDate: makeDate(2024, 1, 31)
        )

        // 2024 is a leap year -> Feb clamps to 29
        XCTAssertEqual(engine.billingDay(for: sub, inYear: 2024, month: 2, calendar: calendar), 29)
        // 2025 is non-leap -> Feb clamps to 28
        XCTAssertEqual(engine.billingDay(for: sub, inYear: 2025, month: 2, calendar: calendar), 28)
        // April has 30 days
        XCTAssertEqual(engine.billingDay(for: sub, inYear: 2025, month: 4, calendar: calendar), 30)
        // May has 31 days
        XCTAssertEqual(engine.billingDay(for: sub, inYear: 2025, month: 5, calendar: calendar), 31)
        // Before start month returns nil
        XCTAssertNil(engine.billingDay(for: sub, inYear: 2023, month: 12, calendar: calendar))
    }

    func testYearlyLeapDayRenewal() {
        let sub = Subscription(
            name: "LeapYearly",
            amount: 120,
            currency: .usd,
            cycle: .yearly,
            startDate: makeDate(2024, 2, 29)
        )

        XCTAssertEqual(engine.billingDay(for: sub, inYear: 2024, month: 2, calendar: calendar), 29)
        XCTAssertNil(engine.billingDay(for: sub, inYear: 2024, month: 3, calendar: calendar))
        XCTAssertEqual(engine.billingDay(for: sub, inYear: 2025, month: 2, calendar: calendar), 28)
        XCTAssertEqual(engine.billingDay(for: sub, inYear: 2028, month: 2, calendar: calendar), 29)
    }

    func testMondayFirstMonthGrid() {
        // January 2026 starts on Thursday (1st), matching the reference mockup:
        // MON=29, TUE=30, WED=31, THU=1
        let jan2026 = makeDate(2026, 1, 16)
        let netflix = Subscription(
            name: "Netflix",
            amount: 15.49,
            currency: .usd,
            cycle: .monthly,
            startDate: makeDate(2025, 6, 2)
        )

        let grid = engine.monthGrid(for: jan2026, subscriptions: [netflix], today: jan2026, calendar: calendar)
        XCTAssertEqual(grid.count, 35)
        XCTAssertEqual(grid[0].dayNumber, 29)
        XCTAssertFalse(grid[0].isInCurrentMonth)
        XCTAssertEqual(grid[3].dayNumber, 1)
        XCTAssertTrue(grid[3].isInCurrentMonth)

        // Jan 2 is index 4
        XCTAssertEqual(grid[4].dayNumber, 2)
        XCTAssertEqual(grid[4].subscriptions.count, 1)
        XCTAssertTrue(grid[4].hasMonthly)

        // Jan 16 is today
        let todayCells = grid.filter { $0.isToday }
        XCTAssertEqual(todayCells.count, 1)
        XCTAssertEqual(todayCells[0].dayNumber, 16)
    }

    func testMultiCurrencyConversionAndMonthlySummary() {
        var settings = AppSettings(baseCurrency: .cny)
        settings.exchangeRatesPerUSD = [
            "USD": 1.0,
            "CNY": 7.0,
            "HKD": 7.7
        ]

        let monthlyUSD = Subscription(
            name: "Claude",
            amount: 20.0,
            currency: .usd,
            cycle: .monthly,
            startDate: makeDate(2026, 1, 4)
        )
        let yearlyCNY = Subscription(
            name: "AnnualTool",
            amount: 120.0,
            currency: .cny,
            cycle: .yearly,
            startDate: makeDate(2025, 6, 10)
        )

        let summary = engine.monthSummary(
            for: makeDate(2026, 1, 16),
            subscriptions: [monthlyUSD, yearlyCNY],
            settings: settings,
            calendar: calendar
        )

        XCTAssertEqual(summary.totalActiveSubscriptions, 2)
        XCTAssertEqual(summary.newThisMonthCount, 1)
        // 20 * 7 = 140 + (120 / 12 = 10) = 150 CNY normalized monthly
        XCTAssertEqual(summary.normalizedMonthlyTotal, 150.0, accuracy: 0.001)
        // Only monthlyUSD bills in Jan 2026 => 140 CNY due this month
        XCTAssertEqual(summary.dueThisMonthTotal, 140.0, accuracy: 0.001)
        XCTAssertEqual(converter.format(amount: 150.0, currency: .cny), "¥150.00")
    }

    func testNextBillingDateAndCountdown() {
        let sub = Subscription(
            name: "Spotify",
            amount: 10,
            currency: .usd,
            cycle: .monthly,
            startDate: makeDate(2025, 1, 20)
        )

        let ref = makeDate(2026, 1, 16)
        let days = engine.daysUntilNextBilling(for: sub, from: ref, calendar: calendar)
        XCTAssertEqual(days, 4)

        let refAfter = makeDate(2026, 1, 21)
        let nextDate = engine.nextBillingDate(for: sub, from: refAfter, calendar: calendar)
        let comps = calendar.dateComponents([.year, .month, .day], from: nextDate!)
        XCTAssertEqual(comps.year, 2026)
        XCTAssertEqual(comps.month, 2)
        XCTAssertEqual(comps.day, 20)
    }

    func testLocalPersistenceRoundTrip() throws {
        let tmpDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("octopus-tests-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tmpDir) }

        let fileURL = tmpDir.appendingPathComponent("data.json")
        let persistence = LocalPersistence(fileURL: fileURL)

        let sample = SampleData.makeDemoSubscriptions(referenceDate: makeDate(2026, 1, 16), calendar: calendar)
        let snapshot = OctopusDataSnapshot(subscriptions: sample, settings: AppSettings(baseCurrency: .usd))
        try persistence.save(snapshot)

        XCTAssertTrue(persistence.fileExists())
        let loaded = try persistence.load()
        XCTAssertEqual(loaded.subscriptions.count, sample.count)
        XCTAssertEqual(loaded.settings.baseCurrency, .usd)
        XCTAssertEqual(loaded.subscriptions.first?.name, sample.first?.name)
    }

    func testBrandCatalogAndDomainNormalization() {
        XCTAssertGreaterThanOrEqual(BrandCatalog.all.count, 25)
        XCTAssertEqual(BrandCatalog.normalizeDomain("https://www.bilibili.com/video/123"), "bilibili.com")
        XCTAssertEqual(BrandCatalog.normalizeDomain("  Claude.AI  "), "claude.ai")
        XCTAssertEqual(BrandCatalog.normalizeDomain(""), "")
    }

    func testInsightsUpcomingAndBackupMerge() throws {
        let ref = makeDate(2026, 1, 16)
        let soon = Subscription(
            name: "SoonSub",
            amount: 10,
            currency: .usd,
            cycle: .monthly,
            startDate: makeDate(2025, 1, 18)
        )
        let later = Subscription(
            name: "LaterSub",
            amount: 120,
            currency: .usd,
            cycle: .yearly,
            startDate: makeDate(2025, 1, 25)
        )

        let settings = AppSettings(baseCurrency: .usd)
        let insights = InsightsEngine().computeInsights(
            subscriptions: [later, soon],
            settings: settings,
            referenceDate: ref,
            horizonDays: 30,
            calendar: calendar
        )

        XCTAssertEqual(insights.upcomingRenewals.count, 2)
        XCTAssertEqual(insights.upcomingRenewals[0].subscription.name, "SoonSub")
        XCTAssertEqual(insights.upcomingRenewals[0].daysUntil, 2)
        XCTAssertEqual(insights.upcomingRenewals[1].subscription.name, "LaterSub")
        XCTAssertEqual(insights.upcomingRenewals[1].daysUntil, 9)
        XCTAssertEqual(insights.monthlyShareRatio, 0.5, accuracy: 0.001)

        // Backup encode/decode + merge test
        let snap1 = OctopusDataSnapshot(subscriptions: [soon], settings: settings)
        let snap2 = OctopusDataSnapshot(subscriptions: [later], settings: settings)
        let encoded = try BackupCodec.encode(snap2)
        let decoded = try BackupCodec.decode(encoded)
        let merged = BackupCodec.applyImport(current: snap1, imported: decoded, mode: .merge)
        XCTAssertEqual(merged.subscriptions.count, 2)

        let replaced = BackupCodec.applyImport(current: snap1, imported: decoded, mode: .replace)
        XCTAssertEqual(replaced.subscriptions.count, 1)
        XCTAssertEqual(replaced.subscriptions[0].name, "LaterSub")
    }

    func testReminderPlannerScheduling() {
        let now = calendar.date(from: DateComponents(year: 2026, month: 1, day: 16, hour: 8, minute: 0))!
        let subDefault = Subscription(
            name: "Claude",
            amount: 20,
            currency: .usd,
            cycle: .monthly,
            startDate: makeDate(2025, 6, 20),
            reminderDaysBefore: nil
        )
        let subMuted = Subscription(
            name: "MutedSub",
            amount: 10,
            currency: .usd,
            cycle: .monthly,
            startDate: makeDate(2025, 6, 18),
            reminderDaysBefore: -1
        )
        let subCustom = Subscription(
            name: "Netflix",
            amount: 15,
            currency: .usd,
            cycle: .monthly,
            startDate: makeDate(2025, 6, 19),
            reminderDaysBefore: 3
        )

        var settings = AppSettings()
        settings.notificationsEnabled = true
        settings.defaultReminderDaysBefore = 1
        settings.reminderHour = 9
        settings.reminderMinute = 0

        let planner = ReminderPlanner()
        let reminders = planner.buildReminders(
            subscriptions: [subDefault, subMuted, subCustom],
            settings: settings,
            now: now,
            calendar: calendar
        )

        // Muted is skipped; subCustom fires Jan 16 09:00 (3 days before Jan 19); subDefault fires Jan 19 09:00
        XCTAssertEqual(reminders.count, 2)
        XCTAssertEqual(reminders[0].subscriptionId, subCustom.id)
        XCTAssertEqual(calendar.component(.day, from: reminders[0].fireDate), 16)
        XCTAssertEqual(calendar.component(.hour, from: reminders[0].fireDate), 9)

        XCTAssertEqual(reminders[1].subscriptionId, subDefault.id)
        XCTAssertEqual(calendar.component(.day, from: reminders[1].fireDate), 19)

        // Disabled notifications yields empty list
        settings.notificationsEnabled = false
        XCTAssertTrue(planner.buildReminders(subscriptions: [subDefault], settings: settings, now: now, calendar: calendar).isEmpty)
    }

    func testSnapshotMergerConflictAndTombstone() {
        let t1 = makeDate(2026, 1, 10)
        let t2 = makeDate(2026, 1, 12)
        let sharedId = UUID()

        let localShared = Subscription(
            id: sharedId,
            name: "Netflix Basic",
            amount: 10,
            currency: .usd,
            cycle: .monthly,
            startDate: t1,
            createdAt: t1,
            updatedAt: t1
        )
        let remoteSharedNewer = Subscription(
            id: sharedId,
            name: "Netflix Premium",
            amount: 22.99,
            currency: .usd,
            cycle: .monthly,
            startDate: t1,
            createdAt: t1,
            updatedAt: t2
        )

        let deletedId = UUID()
        let localAlive = Subscription(
            id: deletedId,
            name: "OldService",
            amount: 5,
            currency: .usd,
            cycle: .monthly,
            startDate: t1,
            createdAt: t1,
            updatedAt: t1
        )
        let remoteTombstone = Subscription(
            id: deletedId,
            name: "OldService",
            amount: 5,
            currency: .usd,
            cycle: .monthly,
            startDate: t1,
            createdAt: t1,
            updatedAt: t2,
            deletedAt: t2
        )

        let localOnly = Subscription(name: "LocalOnly", amount: 8, currency: .cny, cycle: .monthly, startDate: t1, createdAt: t1, updatedAt: t1)
        let remoteOnly = Subscription(name: "RemoteOnly", amount: 18, currency: .cny, cycle: .yearly, startDate: t1, createdAt: t1, updatedAt: t2)

        let localSnap = OctopusDataSnapshot(subscriptions: [localShared, localAlive, localOnly], settings: AppSettings(baseCurrency: .cny, updatedAt: t1))
        let remoteSnap = OctopusDataSnapshot(subscriptions: [remoteSharedNewer, remoteTombstone, remoteOnly], settings: AppSettings(baseCurrency: .usd, updatedAt: t2))

        let merged = SnapshotMerger.merge(local: localSnap, remote: remoteSnap)
        XCTAssertEqual(merged.subscriptions.count, 4)
        XCTAssertEqual(merged.subscriptions.first(where: { $0.id == sharedId })?.name, "Netflix Premium")
        XCTAssertTrue(merged.subscriptions.first(where: { $0.id == deletedId })?.isDeleted == true)
        XCTAssertNotNil(merged.subscriptions.first(where: { $0.name == "LocalOnly" }))
        XCTAssertNotNil(merged.subscriptions.first(where: { $0.name == "RemoteOnly" }))
        XCTAssertEqual(merged.settings.baseCurrency, .usd)
    }

    func testICloudDriveSyncEngineRoundTrip() throws {
        let tmpDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("octopus-icloud-test-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tmpDir) }

        let syncFile = tmpDir.appendingPathComponent("data.json")
        let syncEngine = ICloudDriveSyncEngine(customSyncFileURL: syncFile)

        let macA = OctopusDataSnapshot(
            subscriptions: [Subscription(name: "FromMacA", amount: 20, currency: .usd, cycle: .monthly)],
            settings: AppSettings(baseCurrency: .cny)
        )
        let resA = syncEngine.sync(local: macA)
        guard case .synced(let snapA, _, _) = resA else {
            return XCTFail("Expected Mac A sync to succeed")
        }
        XCTAssertEqual(snapA.subscriptions.count, 1)

        let macB = OctopusDataSnapshot(
            subscriptions: [Subscription(name: "FromMacB", amount: 68, currency: .cny, cycle: .monthly)],
            settings: AppSettings(baseCurrency: .cny)
        )
        let resB = syncEngine.sync(local: macB)
        guard case .synced(let snapB, _, _) = resB else {
            return XCTFail("Expected Mac B sync to succeed")
        }
        XCTAssertEqual(snapB.subscriptions.count, 2)
        XCTAssertTrue(snapB.subscriptions.contains(where: { $0.name == "FromMacA" }))
        XCTAssertTrue(snapB.subscriptions.contains(where: { $0.name == "FromMacB" }))
    }

    func testTrilingualLocalizationAndBackwardsCompatibleSettings() throws {
        XCTAssertEqual(AppLanguage.system.resolved(preferredLanguages: ["ja-JP"]), .ja)
        XCTAssertEqual(AppLanguage.system.resolved(preferredLanguages: ["zh-Hans-CN"]), .zhHans)
        XCTAssertEqual(AppLanguage.system.resolved(preferredLanguages: ["en-US"]), .en)

        let en = L10n(language: .en)
        let zh = L10n(language: .zhHans)
        let ja = L10n(language: .ja)

        XCTAssertEqual(en.today, "Today")
        XCTAssertEqual(zh.today, "今天")
        XCTAssertEqual(ja.today, "今日")
        XCTAssertEqual(en.weekdays.count, 7)
        XCTAssertEqual(zh.weekdays.count, 7)
        XCTAssertEqual(ja.weekdays.count, 7)

        // Legacy settings JSON without `language` field decodes cleanly with `.system`
        let legacyJSON = """
        {
          "baseCurrency": "USD",
          "exchangeRatesPerUSD": {"USD": 1.0, "CNY": 7.25},
          "appearance": "dark",
          "notificationsEnabled": true,
          "defaultReminderDaysBefore": 1,
          "reminderHour": 9,
          "reminderMinute": 0,
          "iCloudSyncEnabled": false,
          "updatedAt": "2026-11-28T00:00:00Z"
        }
        """.data(using: .utf8)!
        let decoded = try LocalPersistence.makeDecoder().decode(AppSettings.self, from: legacyJSON)
        XCTAssertEqual(decoded.language, .system)
        XCTAssertEqual(decoded.baseCurrency, .usd)
    }

    func testQuarterlyAndOneTimeBillingCycles() {
        let quarterly = Subscription(
            name: "QuarterlyPass",
            amount: 90,
            currency: .usd,
            cycle: .quarterly,
            startDate: makeDate(2026, 1, 31)
        )
        let oneTime = Subscription(
            name: "LifetimeLicense",
            amount: 50,
            currency: .usd,
            cycle: .oneTime,
            startDate: makeDate(2026, 1, 15)
        )

        // Quarterly bills in Jan (31), Apr (clamped to 30), Jul (31), Oct (31) — NOT Feb or Mar
        XCTAssertEqual(engine.billingDay(for: quarterly, inYear: 2026, month: 1, calendar: calendar), 31)
        XCTAssertNil(engine.billingDay(for: quarterly, inYear: 2026, month: 2, calendar: calendar))
        XCTAssertEqual(engine.billingDay(for: quarterly, inYear: 2026, month: 4, calendar: calendar), 30)
        XCTAssertEqual(engine.billingDay(for: quarterly, inYear: 2026, month: 7, calendar: calendar), 31)

        // One-time bills ONLY in Jan 2026 on day 15
        XCTAssertEqual(engine.billingDay(for: oneTime, inYear: 2026, month: 1, calendar: calendar), 15)
        XCTAssertNil(engine.billingDay(for: oneTime, inYear: 2026, month: 2, calendar: calendar))
        XCTAssertNil(engine.billingDay(for: oneTime, inYear: 2027, month: 1, calendar: calendar))

        // Next billing date for oneTime after Jan 15 is nil
        XCTAssertNil(engine.nextBillingDate(for: oneTime, from: makeDate(2026, 1, 16), calendar: calendar))
        XCTAssertNotNil(engine.nextBillingDate(for: oneTime, from: makeDate(2026, 1, 15), calendar: calendar))

        // Monthly summary: quarterly normalizes to 90/3 = 30; oneTime is NOT added to recurring normalized total,
        // but IS included in dueThisMonthTotal for Jan 2026 (90 + 50 = 140).
        let summary = engine.monthSummary(
            for: makeDate(2026, 1, 10),
            subscriptions: [quarterly, oneTime],
            settings: AppSettings(baseCurrency: .usd),
            calendar: calendar
        )
        XCTAssertEqual(summary.normalizedMonthlyTotal, 30.0, accuracy: 0.001)
        XCTAssertEqual(summary.dueThisMonthTotal, 140.0, accuracy: 0.001)
    }
}
