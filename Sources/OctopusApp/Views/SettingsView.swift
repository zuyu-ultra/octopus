import AppKit
import SwiftUI
import UniformTypeIdentifiers
import OctopusCore

struct SettingsView: View {
    @Bindable var store: SubscriptionViewModel
    @Environment(\.colorScheme) private var colorScheme

    @State private var feedbackMessage: String?
    private var notificationManager: NotificationManager { NotificationManager.shared }
    private var launchManager: LaunchAtLoginManager { LaunchAtLoginManager.shared }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: 10) {
                Button {
                    store.activePanel = .calendar
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 11, weight: .semibold))
                        Text("日历")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(OctopusTheme.pillButtonBackground(colorScheme)))
                    .overlay(Capsule().strokeBorder(OctopusTheme.pillButtonBorder(colorScheme), lineWidth: 1))
                }
                .buttonStyle(.plain)

                Text("偏好设置与备份")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))

                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.top, 11)
            .padding(.bottom, 8)

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    // Appearance & Base Currency
                    sectionCard(title: "显示与币种") {
                        HStack {
                            Text("外观模式")
                                .font(.system(size: 12))
                            Spacer()
                            Picker("", selection: Binding(
                                get: { store.settings.appearance },
                                set: { newVal in
                                    store.settings.appearance = newVal
                                    store.settings.updatedAt = Date()
                                    store.save()
                                }
                            )) {
                                ForEach(AppAppearance.allCases) { mode in
                                    Text(mode.displayName).tag(mode)
                                }
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                            .frame(width: 180)
                        }

                        Divider()

                        HStack {
                            Text("主汇总币种")
                                .font(.system(size: 12))
                            Spacer()
                            Picker("", selection: Binding(
                                get: { store.settings.baseCurrency },
                                set: { newVal in
                                    store.settings.baseCurrency = newVal
                                    store.settings.updatedAt = Date()
                                    store.save()
                                }
                            )) {
                                ForEach(CurrencyCode.allCases) { code in
                                    Text(code.displayName).tag(code)
                                }
                            }
                            .labelsHidden()
                            .frame(width: 170)
                        }
                    }

                    // Notifications & Launch at Login
                    sectionCard(title: "到期提醒与系统集成") {
                        Toggle(isOn: Binding(
                            get: { store.settings.notificationsEnabled },
                            set: { enabled in
                                store.settings.notificationsEnabled = enabled
                                store.settings.updatedAt = Date()
                                store.save()
                                if enabled {
                                    Task { _ = await notificationManager.requestAuthorization() }
                                }
                            }
                        )) {
                            VStack(alignment: .leading, spacing: 1) {
                                Text("开启系统到期提醒通知")
                                    .font(.system(size: 12))
                                Text("状态：\(notificationManager.authorizationStatusText)")
                                    .font(.system(size: 10))
                                    .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                            }
                        }
                        .toggleStyle(.switch)
                        .controlSize(.small)

                        if store.settings.notificationsEnabled {
                            HStack(spacing: 6) {
                                Text("提前")
                                    .font(.system(size: 11))
                                Picker("", selection: Binding(
                                    get: { store.settings.defaultReminderDaysBefore },
                                    set: { val in
                                        store.settings.defaultReminderDaysBefore = val
                                        store.settings.updatedAt = Date()
                                        store.save()
                                    }
                                )) {
                                    Text("当天").tag(0)
                                    Text("1 天").tag(1)
                                    Text("3 天").tag(3)
                                    Text("7 天").tag(7)
                                }
                                .labelsHidden()
                                .frame(width: 64)

                                Text("时刻")
                                    .font(.system(size: 11))
                                Picker("", selection: Binding(
                                    get: { store.settings.reminderHour },
                                    set: { val in
                                        store.settings.reminderHour = val
                                        store.settings.updatedAt = Date()
                                        store.save()
                                    }
                                )) {
                                    ForEach(7..<23, id: \.self) { h in
                                        Text(String(format: "%02d:00", h)).tag(h)
                                    }
                                }
                                .labelsHidden()
                                .frame(width: 68)

                                Spacer(minLength: 4)

                                Button("测试") {
                                    Task {
                                        feedbackMessage = await notificationManager.sendTestNotification()
                                    }
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.mini)
                            }
                        }

                        Divider()

                        Toggle(isOn: Binding(
                            get: { launchManager.isEnabled },
                            set: { enabled in
                                launchManager.setEnabled(enabled)
                                if let note = launchManager.statusNote {
                                    feedbackMessage = note
                                }
                            }
                        )) {
                            VStack(alignment: .leading, spacing: 1) {
                                Text("登录 macOS 时自动启动 Octopus")
                                    .font(.system(size: 12))
                                if let note = launchManager.statusNote {
                                    Text(note)
                                        .font(.system(size: 10))
                                        .foregroundStyle(OctopusTheme.accentOrange)
                                }
                            }
                        }
                        .toggleStyle(.switch)
                        .controlSize(.small)
                    }

                    // Custom Exchange Rates
                    sectionCard(title: "自定义汇率（相对 1 USD）") {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(CurrencyCode.allCases.filter { $0 != .usd }) { code in
                                HStack(spacing: 6) {
                                    Text(code.rawValue)
                                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                        .frame(width: 34, alignment: .leading)
                                    TextField(
                                        "",
                                        value: Binding(
                                            get: { store.settings.ratePerUSD(for: code) },
                                            set: { newVal in
                                                if newVal > 0 {
                                                    store.settings.exchangeRatesPerUSD[code.rawValue] = newVal
                                                    store.settings.updatedAt = Date()
                                                    store.save()
                                                }
                                            }
                                        ),
                                        format: .number.precision(.fractionLength(0...4))
                                    )
                                    .textFieldStyle(.roundedBorder)
                                    .font(.system(size: 11.5, design: .monospaced))
                                }
                            }
                        }

                        HStack {
                            Spacer()
                            Button("恢复默认汇率") {
                                store.settings.exchangeRatesPerUSD = AppSettings.defaultRates
                                store.settings.updatedAt = Date()
                                store.save()
                                feedbackMessage = "已恢复默认参考汇率"
                            }
                            .font(.system(size: 11))
                            .buttonStyle(.plain)
                            .foregroundStyle(OctopusTheme.accentOrange)
                        }
                    }

                    // iCloud Sync
                    sectionCard(title: "iCloud 跨设备同步") {
                        Toggle(isOn: Binding(
                            get: { store.settings.iCloudSyncEnabled },
                            set: { enabled in
                                store.settings.iCloudSyncEnabled = enabled
                                store.settings.updatedAt = Date()
                                store.save(triggerSync: false)
                                if enabled {
                                    store.syncWithICloudNow()
                                } else {
                                    store.iCloudStatusText = "未开启"
                                }
                            }
                        )) {
                            VStack(alignment: .leading, spacing: 1) {
                                Text("通过 iCloud Drive 同步订阅与汇率")
                                    .font(.system(size: 12))
                                Text(iCloudSubtitle)
                                    .font(.system(size: 10))
                                    .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                            }
                        }
                        .toggleStyle(.switch)
                        .controlSize(.small)

                        if store.settings.iCloudSyncEnabled {
                            HStack {
                                Text("自动基于时间戳无冲突合并多台 Mac 数据")
                                    .font(.system(size: 10.5))
                                    .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                                Spacer()
                                Button(store.isSyncing ? "同步中..." : "立即同步") {
                                    store.syncWithICloudNow()
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.mini)
                                .disabled(store.isSyncing)
                            }
                        }
                    }

                    // Backup & Restore
                    sectionCard(title: "数据导入与导出（JSON）") {
                        HStack(spacing: 8) {
                            Button {
                                exportBackup()
                            } label: {
                                Label("导出 JSON 备份", systemImage: "square.and.arrow.up")
                                    .font(.system(size: 11.5, weight: .medium))
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)

                            Button {
                                importBackup(mode: .merge)
                            } label: {
                                Label("合并导入", systemImage: "square.and.arrow.down")
                                    .font(.system(size: 11.5, weight: .medium))
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)

                            Button {
                                importBackup(mode: .replace)
                            } label: {
                                Text("覆盖导入")
                                    .font(.system(size: 11.5, weight: .medium))
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }

                        HStack {
                            Button("载入示例数据") {
                                store.subscriptions = SampleData.makeDemoSubscriptions()
                                store.save()
                                feedbackMessage = "已载入示例订阅数据"
                            }
                            .font(.system(size: 11))
                            .buttonStyle(.plain)
                            .foregroundStyle(OctopusTheme.secondaryText(colorScheme))

                            Spacer()

                            Button("退出 Octopus") {
                                NSApplication.shared.terminate(nil)
                            }
                            .font(.system(size: 11, weight: .medium))
                            .buttonStyle(.plain)
                            .foregroundStyle(.red)
                        }
                        .padding(.top, 2)
                    }

                    if let feedbackMessage {
                        Text(feedbackMessage)
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(OctopusTheme.accentOrange)
                            .padding(.horizontal, 4)
                    }
                }
                .padding(10)
            }
            .frame(maxHeight: 375)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(OctopusTheme.innerCardBackground(colorScheme))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(OctopusTheme.innerCardBorder(colorScheme), lineWidth: 0.9)
            )
            .padding(.horizontal, 8)
            .padding(.bottom, 9)
        }
        .background(OctopusTheme.outerBackground(colorScheme))
        .frame(width: 364)
        .task {
            await notificationManager.refreshStatus()
            launchManager.refresh()
        }
    }

    private func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
            VStack(alignment: .leading, spacing: 8) {
                content()
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(OctopusTheme.dayCellBackground(colorScheme).opacity(0.75))
            )
        }
    }

    private var iCloudSubtitle: String {
        if let last = store.lastSyncedAt {
            let fmt = DateFormatter()
            fmt.dateFormat = "HH:mm:ss"
            return "状态：\(store.iCloudStatusText)（上次同步 \(fmt.string(from: last))）"
        }
        return "状态：\(store.iCloudStatusText)"
    }

    private func exportBackup() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "octopus-subscriptions-backup.json"
        panel.title = "导出 Octopus 订阅备份"
        NSApp.activate(ignoringOtherApps: true)
        if panel.runModal() == .OK, let url = panel.url {
            do {
                let snapshot = OctopusDataSnapshot(
                    subscriptions: store.subscriptions,
                    settings: store.settings,
                    exportedAt: Date()
                )
                let data = try BackupCodec.encode(snapshot)
                try data.write(to: url, options: .atomic)
                feedbackMessage = "已导出至 \(url.lastPathComponent)"
            } catch {
                feedbackMessage = "导出失败：\(error.localizedDescription)"
            }
        }
    }

    private func importBackup(mode: BackupImportMode) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.title = mode == .merge ? "选择要合并导入的 JSON 备份" : "选择要覆盖导入的 JSON 备份"
        NSApp.activate(ignoringOtherApps: true)
        if panel.runModal() == .OK, let url = panel.url {
            do {
                let data = try Data(contentsOf: url)
                let imported = try BackupCodec.decode(data)
                let current = OctopusDataSnapshot(subscriptions: store.subscriptions, settings: store.settings)
                let result = BackupCodec.applyImport(current: current, imported: imported, mode: mode)
                store.subscriptions = result.subscriptions
                store.settings = result.settings
                store.save()
                feedbackMessage = "导入成功（当前共 \(store.activeSubscriptions.count) 条订阅）"
            } catch {
                feedbackMessage = "导入失败：JSON 格式无效或文件损坏"
            }
        }
    }
}
