import AppKit
import SwiftUI
import UniformTypeIdentifiers
import OctopusCore

struct SettingsView: View {
    @Bindable var store: SubscriptionViewModel
    @Environment(\.colorScheme) private var colorScheme
    private var l10n: L10n { store.l10n }

    @State private var feedbackMessage: String?
    private var notificationManager: NotificationManager { NotificationManager.shared }
    private var launchManager: LaunchAtLoginManager { LaunchAtLoginManager.shared }

    var body: some View {
        VStack(spacing: 0) {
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
            }
            .padding(.horizontal, 12)
            .padding(.top, 11)
            .padding(.bottom, 9)

            ScrollView {
                VStack(alignment: .leading, spacing: 11) {
                    // Display, Language & Base Currency
                    sectionCard(title: l10n.sectionDisplay) {
                        HStack {
                            Text(l10n.languageLabel)
                                .font(.system(size: 11.5))
                            Spacer()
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
                            .frame(width: 150)
                        }

                        Divider()

                        HStack {
                            Text(l10n.appearanceLabel)
                                .font(.system(size: 11.5))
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
                                    Text(l10n.appearanceName(mode)).tag(mode)
                                }
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                            .frame(width: 196)
                        }

                        Divider()

                        HStack {
                            Text(l10n.baseCurrencyLabel)
                                .font(.system(size: 11.5))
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
                                    Text(l10n.currencyName(code)).tag(code)
                                }
                            }
                            .labelsHidden()
                            .frame(width: 150)
                        }
                    }

                    // Notifications & Launch at Login
                    sectionCard(title: l10n.sectionNotifications) {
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
                                Text(l10n.enableNotifications)
                                    .font(.system(size: 11.5))
                                Text(l10n.statusPrefix(notificationManager.statusText(l10n: l10n), lastTime: nil))
                                    .font(.system(size: 9.5))
                                    .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                            }
                        }
                        .toggleStyle(.switch)
                        .controlSize(.small)

                        if store.settings.notificationsEnabled {
                            HStack(spacing: 6) {
                                Text(l10n.advanceLabel)
                                    .font(.system(size: 11))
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
                                .frame(width: 78)

                                Text(l10n.timeLabel)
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

                                Button(l10n.testBtn) {
                                    Task {
                                        feedbackMessage = await notificationManager.sendTestNotification(l10n: l10n)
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
                                Text(l10n.launchAtLogin)
                                    .font(.system(size: 11.5))
                                if let note = launchManager.statusNote {
                                    Text(note)
                                        .font(.system(size: 9.5))
                                        .foregroundStyle(OctopusTheme.accentOrange)
                                }
                            }
                        }
                        .toggleStyle(.switch)
                        .controlSize(.small)
                    }

                    // Custom Exchange Rates
                    sectionCard(title: l10n.sectionRates) {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 7) {
                            ForEach(CurrencyCode.allCases.filter { $0 != .usd }) { code in
                                HStack(spacing: 5) {
                                    Text(code.rawValue)
                                        .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                                        .frame(width: 32, alignment: .leading)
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
                                    .font(.system(size: 11, design: .monospaced))
                                }
                            }
                        }

                        HStack {
                            Spacer()
                            Button(l10n.resetDefaultRates) {
                                store.settings.exchangeRatesPerUSD = AppSettings.defaultRates
                                store.settings.updatedAt = Date()
                                store.save()
                                feedbackMessage = l10n.ratesResetDone
                            }
                            .font(.system(size: 10.5))
                            .buttonStyle(.plain)
                            .foregroundStyle(OctopusTheme.accentOrange)
                        }
                    }

                    // iCloud Sync
                    sectionCard(title: l10n.sectionICloud) {
                        Toggle(isOn: Binding(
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
                        )) {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(l10n.enableICloud)
                                    .font(.system(size: 11.5))
                                Text(iCloudSubtitle)
                                    .font(.system(size: 9.5))
                                    .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                            }
                        }
                        .toggleStyle(.switch)
                        .controlSize(.small)

                        if store.settings.iCloudSyncEnabled {
                            HStack {
                                Text(l10n.iCloudDesc)
                                    .font(.system(size: 10))
                                    .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                                Spacer()
                                Button(store.isSyncing ? l10n.syncing : l10n.syncNow) {
                                    store.syncWithICloudNow()
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.mini)
                                .disabled(store.isSyncing)
                            }
                        }
                    }

                    // Backup & Restore
                    sectionCard(title: l10n.sectionBackup) {
                        HStack(spacing: 6) {
                            Button {
                                exportBackup()
                            } label: {
                                Label(l10n.exportJson, systemImage: "square.and.arrow.up")
                                    .font(.system(size: 11, weight: .medium))
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)

                            Button {
                                importBackup(mode: .merge)
                            } label: {
                                Label(l10n.mergeImport, systemImage: "square.and.arrow.down")
                                    .font(.system(size: 11, weight: .medium))
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)

                            Button {
                                importBackup(mode: .replace)
                            } label: {
                                Text(l10n.replaceImport)
                                    .font(.system(size: 11, weight: .medium))
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }

                        HStack {
                            Button(l10n.loadDemoData) {
                                store.subscriptions = SampleData.makeDemoSubscriptions()
                                store.save()
                                feedbackMessage = l10n.loadedDemoFeedback
                            }
                            .font(.system(size: 10.5))
                            .buttonStyle(.plain)
                            .foregroundStyle(OctopusTheme.secondaryText(colorScheme))

                            Spacer()

                            Button(l10n.quitApp) {
                                NSApplication.shared.terminate(nil)
                            }
                            .font(.system(size: 10.5, weight: .medium))
                            .buttonStyle(.plain)
                            .foregroundStyle(.red)
                        }
                        .padding(.top, 2)
                    }

                    if let feedbackMessage {
                        Text(feedbackMessage)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(OctopusTheme.accentOrange)
                            .padding(.horizontal, 4)
                    }
                }
                .padding(10)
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

    private func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
            VStack(alignment: .leading, spacing: 7) {
                content()
            }
            .padding(9)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(OctopusTheme.dayCellBackground(colorScheme).opacity(0.75))
            )
        }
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
