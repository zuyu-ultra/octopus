import AppKit
import SwiftUI
import UniformTypeIdentifiers
import OctopusCore

private enum SettingsTab: String, CaseIterable, Identifiable {
    case general
    case currency
    case sync

    var id: String { rawValue }
}

struct SettingsView: View {
    @Bindable var store: SubscriptionViewModel
    @Environment(\.colorScheme) private var colorScheme
    private var l10n: L10n { store.l10n }

    @State private var selectedTab: SettingsTab = .general
    @State private var feedbackMessage: String?

    private var notificationManager: NotificationManager { NotificationManager.shared }
    private var launchManager: LaunchAtLoginManager { LaunchAtLoginManager.shared }

    var body: some View {
        VStack(spacing: 0) {
            // Top bar
            HStack(spacing: 8) {
                Button {
                    store.activePanel = .calendar
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 10.5, weight: .semibold))
                        Text(l10n.calendarBack)
                            .font(.system(size: 11.5, weight: .medium))
                    }
                    .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(OctopusTheme.pillButtonBackground(colorScheme)))
                    .overlay(Capsule().strokeBorder(OctopusTheme.pillButtonBorder(colorScheme), lineWidth: 0.9))
                }
                .buttonStyle(.plain)

                Text(l10n.settingsTitle)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))

                Spacer()

                Button {
                    NSApplication.shared.terminate(nil)
                } label: {
                    Image(systemName: "power")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(OctopusTheme.pillButtonBackground(colorScheme)))
                        .overlay(Circle().strokeBorder(OctopusTheme.pillButtonBorder(colorScheme), lineWidth: 0.9))
                }
                .buttonStyle(.plain)
                .help(l10n.quitApp)
            }
            .padding(.horizontal, 12)
            .padding(.top, 11)
            .padding(.bottom, 9)

            // Main unified inner surface (no nested card-in-card clutter)
            VStack(spacing: 0) {
                // Connected 3-tab segmented switcher
                Picker("", selection: $selectedTab) {
                    Text(l10n.settingsTabGeneral).tag(SettingsTab.general)
                    Text(l10n.settingsTabCurrency).tag(SettingsTab.currency)
                    Text(l10n.settingsTabSync).tag(SettingsTab.sync)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .padding(.horizontal, 12)
                .padding(.top, 12)
                .padding(.bottom, 10)

                Divider()
                    .opacity(0.5)

                // Tab content
                Group {
                    switch selectedTab {
                    case .general:
                        generalTab
                    case .currency:
                        currencyTab
                    case .sync:
                        syncTab
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                if let feedbackMessage {
                    Divider().opacity(0.4)
                    HStack(spacing: 6) {
                        Circle()
                            .fill(OctopusTheme.accentOrange)
                            .frame(width: 5, height: 5)
                        Text(feedbackMessage)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                            .lineLimit(1)
                        Spacer()
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(OctopusTheme.innerCardBackground(colorScheme))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(OctopusTheme.innerCardBorder(colorScheme), lineWidth: 0.9)
            )
            .padding(.horizontal, 8)
            .padding(.bottom, 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(OctopusTheme.outerBackground(colorScheme))
        .task {
            await notificationManager.refreshStatus()
            launchManager.refresh()
        }
    }

    // MARK: - Tab 1: General (Language, Appearance, Login, Notifications)

    private var generalTab: some View {
        VStack(spacing: 0) {
            settingRow(title: l10n.languageLabel) {
                Picker("", selection: Binding(
                    get: { store.settings.language },
                    set: { newVal in
                        store.settings.language = newVal
                        store.settings.updatedAt = Date()
                        store.save()
                    }
                )) {
                    ForEach(AppLanguage.allCases) { lang in
                        Text(l10n.languageName(lang)).tag(lang)
                    }
                }
                .labelsHidden()
                .frame(width: 132)
            }

            rowDivider

            settingRow(title: l10n.appearanceLabel) {
                Picker("", selection: Binding(
                    get: { store.settings.appearance },
                    set: { newVal in
                        store.settings.appearance = newVal
                        store.settings.updatedAt = Date()
                        store.save()
                    }
                )) {
                    ForEach(AppAppearance.allCases) { mode in
                        Text(l10n.appearanceName(mode)).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 186)
            }

            rowDivider

            settingRow(title: l10n.launchAtLogin, subtitle: launchManager.statusNote) {
                Toggle("", isOn: Binding(
                    get: { launchManager.isEnabled },
                    set: { enabled in
                        launchManager.setEnabled(enabled)
                        if let note = launchManager.statusNote {
                            feedbackMessage = note
                        }
                    }
                ))
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
            }

            rowDivider

            settingRow(
                title: l10n.enableNotifications,
                subtitle: notificationManager.statusText(l10n: l10n)
            ) {
                Toggle("", isOn: Binding(
                    get: { store.settings.notificationsEnabled },
                    set: { enabled in
                        store.settings.notificationsEnabled = enabled
                        store.settings.updatedAt = Date()
                        store.save()
                        if enabled {
                            Task { _ = await notificationManager.requestAuthorization() }
                        }
                    }
                ))
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
            }

            if store.settings.notificationsEnabled {
                HStack(spacing: 8) {
                    Picker("", selection: Binding(
                        get: { store.settings.defaultReminderDaysBefore },
                        set: { val in
                            store.settings.defaultReminderDaysBefore = val
                            store.settings.updatedAt = Date()
                            store.save()
                        }
                    )) {
                        Text(l10n.remindSameDay).tag(0)
                        Text(l10n.remindDaysBefore(1)).tag(1)
                        Text(l10n.remindDaysBefore(3)).tag(3)
                        Text(l10n.remindDaysBefore(7)).tag(7)
                    }
                    .labelsHidden()
                    .frame(width: 96)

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
                    .frame(width: 74)

                    Spacer()

                    Button(l10n.testBtn) {
                        Task {
                            feedbackMessage = await notificationManager.sendTestNotification(l10n: l10n)
                        }
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 12)
            }

            Spacer(minLength: 0)
        }
    }

    // MARK: - Tab 2: Currency & Exchange Rates

    private var currencyTab: some View {
        VStack(spacing: 0) {
            settingRow(title: l10n.baseCurrencyLabel) {
                Picker("", selection: Binding(
                    get: { store.settings.baseCurrency },
                    set: { newVal in
                        store.settings.baseCurrency = newVal
                        store.settings.updatedAt = Date()
                        store.save()
                    }
                )) {
                    ForEach(CurrencyCode.allCases) { code in
                        Text(l10n.currencyName(code)).tag(code)
                    }
                }
                .labelsHidden()
                .frame(width: 152)
            }

            rowDivider

            HStack {
                Text(l10n.sectionRates)
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                Spacer()
                Button(l10n.resetDefaultRates) {
                    store.settings.exchangeRatesPerUSD = AppSettings.defaultRates
                    store.settings.updatedAt = Date()
                    store.save()
                    feedbackMessage = l10n.ratesResetDone
                }
                .font(.system(size: 10.5, weight: .medium))
                .buttonStyle(.plain)
                .foregroundStyle(OctopusTheme.accentOrange)
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .padding(.bottom, 6)

            ScrollView {
                VStack(spacing: 0) {
                    ForEach(CurrencyCode.allCases.filter { $0 != .usd }) { code in
                        HStack {
                            Text(l10n.currencyName(code))
                                .font(.system(size: 12))
                                .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                            Spacer()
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
                            .multilineTextAlignment(.trailing)
                            .font(.system(size: 11.5, design: .monospaced))
                            .frame(width: 86)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)

                        if code != .sgd {
                            rowDivider
                        }
                    }
                }
            }
        }
    }

    // MARK: - Tab 3: iCloud Sync & JSON Backup

    private var syncTab: some View {
        VStack(spacing: 0) {
            settingRow(title: l10n.enableICloud, subtitle: iCloudSubtitle) {
                Toggle("", isOn: Binding(
                    get: { store.settings.iCloudSyncEnabled },
                    set: { enabled in
                        store.settings.iCloudSyncEnabled = enabled
                        store.settings.updatedAt = Date()
                        store.save(triggerSync: false)
                        if enabled {
                            store.syncWithICloudNow()
                        } else {
                            store.iCloudStatusText = l10n.statusOff
                        }
                    }
                ))
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
            }

            if store.settings.iCloudSyncEnabled {
                HStack {
                    Text(l10n.iCloudDesc)
                        .font(.system(size: 11))
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    Spacer()
                    Button(store.isSyncing ? l10n.syncing : l10n.syncNow) {
                        store.syncWithICloudNow()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .disabled(store.isSyncing)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 12)
            }

            rowDivider

            VStack(alignment: .leading, spacing: 10) {
                Text(l10n.sectionBackup)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(OctopusTheme.secondaryText(colorScheme))

                HStack(spacing: 8) {
                    Button {
                        exportBackup()
                    } label: {
                        Label(l10n.exportJson, systemImage: "square.and.arrow.up")
                            .font(.system(size: 11.5, weight: .medium))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(OctopusTheme.accentOrange)
                    .controlSize(.regular)

                    Button {
                        importBackup(mode: .merge)
                    } label: {
                        Label(l10n.mergeImport, systemImage: "square.and.arrow.down")
                            .font(.system(size: 11.5, weight: .medium))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.regular)
                }

                HStack {
                    Spacer()
                    Button(l10n.replaceImport) {
                        importBackup(mode: .replace)
                    }
                    .font(.system(size: 11))
                    .buttonStyle(.plain)
                    .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                }
            }
            .padding(14)

            Spacer(minLength: 0)
        }
    }

    // MARK: - Shared Row Components

    private func settingRow<Control: View>(
        title: String,
        subtitle: String? = nil,
        @ViewBuilder control: () -> Control
    ) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.system(size: 10))
                        .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            control()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
    }

    private var rowDivider: some View {
        Divider()
            .opacity(0.45)
            .padding(.horizontal, 14)
    }

    private var iCloudSubtitle: String {
        let status = store.settings.iCloudSyncEnabled
            ? (store.isSyncing ? l10n.syncing : (store.lastSyncedAt != nil ? l10n.statusSynced : l10n.statusPending))
            : l10n.statusOff
        if let last = store.lastSyncedAt, store.settings.iCloudSyncEnabled {
            let fmt = DateFormatter()
            fmt.dateFormat = "HH:mm:ss"
            return l10n.statusPrefix(status, lastTime: fmt.string(from: last))
        }
        return l10n.statusPrefix(status, lastTime: nil)
    }

    // MARK: - Backup Actions

    private func exportBackup() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "octopus-subscriptions-backup.json"
        panel.title = l10n.exportPanelTitle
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
                feedbackMessage = l10n.exportedTo(url.lastPathComponent)
            } catch {
                feedbackMessage = error.localizedDescription
            }
        }
    }

    private func importBackup(mode: BackupImportMode) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.title = mode == .merge ? l10n.importMergeTitle : l10n.importReplaceTitle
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
                feedbackMessage = l10n.importedCount(store.activeSubscriptions.count)
            } catch {
                feedbackMessage = l10n.importFailed
            }
        }
    }
}
