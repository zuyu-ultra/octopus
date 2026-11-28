import SwiftUI
import OctopusCore

struct SubscriptionEditorView: View {
    @Bindable var store: SubscriptionViewModel
    let existing: Subscription?
    let defaultDate: Date?

    @Environment(\.colorScheme) private var colorScheme
    private var l10n: L10n { store.l10n }

    @State private var name: String = ""
    @State private var amountText: String = ""
    @State private var currency: CurrencyCode = .cny
    @State private var cycle: BillingCycle = .monthly
    @State private var startDate: Date = Date()
    @State private var iconKind: IconKind = .brand
    @State private var iconValue: String = "netflix"
    @State private var tintHex: String = "#F9632B"
    @State private var domainInput: String = ""
    @State private var isFetchingFavicon: Bool = false
    @State private var reminderSelection: Int = -99
    @State private var notes: String = ""
    @State private var errorMessage: String?

    private var currentIconSpec: IconSpec {
        switch iconKind {
        case .brand: return .brand(iconValue, tintHex: tintHex)
        case .favicon: return .favicon(BrandCatalog.normalizeDomain(domainInput.isEmpty ? iconValue : domainInput), tintHex: tintHex)
        case .emoji: return .emoji(iconValue.isEmpty ? "📦" : iconValue, tintHex: tintHex)
        case .sfSymbol: return .sfSymbol(iconValue.isEmpty ? "creditcard.fill" : iconValue, tintHex: tintHex)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button(l10n.cancel) {
                    store.activePanel = .calendar
                }
                .buttonStyle(.plain)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))

                Spacer()

                Text(existing == nil ? l10n.addSubscription : l10n.editSubscription)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))

                Spacer()

                Button(l10n.save) {
                    saveForm()
                }
                .buttonStyle(.plain)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 4.5)
                .background(Capsule().fill(OctopusTheme.accentOrange))
            }
            .padding(.horizontal, 12)
            .padding(.top, 11)
            .padding(.bottom, 9)

            // Scrollable form filling the uniform card height
            ScrollView {
                VStack(alignment: .leading, spacing: 11) {
                    if existing == nil {
                        quickTemplateStrip
                    }

                    // Basic info + live icon preview
                    HStack(spacing: 10) {
                        ServiceIconView(icon: currentIconSpec, name: name.isEmpty ? "S" : name, size: 32)
                            .padding(6)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(OctopusTheme.dayCellBackground(colorScheme))
                            )

                        VStack(alignment: .leading, spacing: 6) {
                            TextField(l10n.namePlaceholder, text: $name)
                                .textFieldStyle(.roundedBorder)
                                .font(.system(size: 12))

                            HStack(spacing: 5) {
                                TextField(l10n.amountPlaceholder, text: $amountText)
                                    .textFieldStyle(.roundedBorder)
                                    .font(.system(size: 12))
                                    .frame(width: 78)

                                Picker("", selection: $currency) {
                                    ForEach(CurrencyCode.allCases) { code in
                                        Text(code.rawValue).tag(code)
                                    }
                                }
                                .labelsHidden()
                                .frame(width: 68)

                                Picker("", selection: $cycle) {
                                    ForEach(BillingCycle.allCases) { item in
                                        Text(l10n.cycleName(item)).tag(item)
                                    }
                                }
                                .pickerStyle(.segmented)
                                .labelsHidden()
                            }
                        }
                    }

                    // Billing date & reminder
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(l10n.billingDateLabel)
                                .font(.system(size: 10.5, weight: .medium))
                                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                            DatePicker("", selection: $startDate, displayedComponents: .date)
                                .labelsHidden()
                                .datePickerStyle(.compact)
                        }

                        Spacer()

                        VStack(alignment: .leading, spacing: 3) {
                            Text(l10n.reminderLabel)
                                .font(.system(size: 10.5, weight: .medium))
                                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                            Picker("", selection: $reminderSelection) {
                                Text(l10n.followGlobalReminder(store.settings.defaultReminderDaysBefore)).tag(-99)
                                Text(l10n.remindSameDay).tag(0)
                                Text(l10n.remindDaysBefore(1)).tag(1)
                                Text(l10n.remindDaysBefore(3)).tag(3)
                                Text(l10n.remindDaysBefore(7)).tag(7)
                                Text(l10n.remindOff).tag(-1)
                            }
                            .labelsHidden()
                            .frame(width: 156)
                        }
                    }

                    iconPickerSection

                    VStack(alignment: .leading, spacing: 4) {
                        Text(l10n.notesLabel)
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                        TextField(l10n.notesPlaceholder, text: $notes)
                            .textFieldStyle(.roundedBorder)
                            .font(.system(size: 12))
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.red)
                    }

                    if let existing {
                        HStack {
                            Spacer()
                            Button(role: .destructive) {
                                store.deleteSubscription(id: existing.id)
                                store.activePanel = .calendar
                            } label: {
                                Label(l10n.deleteThisSubscription, systemImage: "trash")
                                    .font(.system(size: 11.5))
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(.red)
                        }
                        .padding(.top, 2)
                    }
                }
                .padding(12)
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
        .onAppear { populateInitialValues() }
    }

    // MARK: - Quick Template Strip

    private var quickTemplateStrip: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(l10n.quickTemplates)
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(BrandCatalog.all) { tpl in
                        Button {
                            applyTemplate(tpl)
                        } label: {
                            HStack(spacing: 4.5) {
                                ServiceIconView(icon: tpl.icon, name: tpl.name, size: 14)
                                Text(tpl.name)
                                    .font(.system(size: 10.5, weight: .medium))
                                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4.5)
                            .background(Capsule().fill(OctopusTheme.dayCellBackground(colorScheme)))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Icon Picker Section

    private var iconPickerSection: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(l10n.iconStyleLabel)
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                Spacer()
                Picker("", selection: $iconKind) {
                    Text(l10n.iconTabBrand).tag(IconKind.brand)
                    Text(l10n.iconTabDomain).tag(IconKind.favicon)
                    Text(l10n.iconTabEmoji).tag(IconKind.emoji)
                    Text(l10n.iconTabSymbol).tag(IconKind.sfSymbol)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 244)
            }

            switch iconKind {
            case .brand:
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(BrandCatalog.all) { tpl in
                            let selected = (iconValue == tpl.id)
                            Button {
                                iconValue = tpl.id
                                tintHex = tpl.icon.tintHex
                            } label: {
                                ServiceIconView(icon: tpl.icon, name: tpl.name, size: 20)
                                    .frame(width: 32, height: 32)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(OctopusTheme.dayCellBackground(colorScheme))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .strokeBorder(selected ? OctopusTheme.accentOrange : Color.clear, lineWidth: 1.5)
                                    )
                            }
                            .buttonStyle(.plain)
                            .help(tpl.name)
                        }
                    }
                }

            case .favicon:
                HStack(spacing: 8) {
                    TextField(l10n.domainPlaceholder, text: $domainInput)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 12))
                    Button(isFetchingFavicon ? l10n.fetchingIcon : l10n.fetchIcon) {
                        let normalized = BrandCatalog.normalizeDomain(domainInput)
                        iconValue = normalized
                        guard !normalized.isEmpty else { return }
                        isFetchingFavicon = true
                        Task {
                            _ = await FaviconCache.shared.prefetch(rawDomain: normalized)
                            isFetchingFavicon = false
                        }
                    }
                    .controlSize(.small)
                    .disabled(domainInput.trimmingCharacters(in: .whitespaces).isEmpty || isFetchingFavicon)
                }

            case .emoji:
                HStack(spacing: 6) {
                    TextField("📦", text: $iconValue)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 50)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(BrandCatalog.commonEmojis, id: \.self) { em in
                                Button {
                                    iconValue = em
                                } label: {
                                    Text(em)
                                        .font(.system(size: 15))
                                        .frame(width: 28, height: 28)
                                        .background(
                                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                                .fill(iconValue == em ? OctopusTheme.accentOrange.opacity(0.18) : OctopusTheme.dayCellBackground(colorScheme))
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

            case .sfSymbol:
                VStack(alignment: .leading, spacing: 6) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(BrandCatalog.commonSFSymbols, id: \.self) { sym in
                                Button {
                                    iconValue = sym
                                } label: {
                                    Image(systemName: sym)
                                        .font(.system(size: 12.5, weight: .semibold))
                                        .foregroundStyle(Color(hex: tintHex))
                                        .frame(width: 28, height: 28)
                                        .background(
                                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                                .fill(OctopusTheme.dayCellBackground(colorScheme))
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                                .strokeBorder(iconValue == sym ? OctopusTheme.accentOrange : Color.clear, lineWidth: 1.5)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    colorSwatches
                }
            }
        }
    }

    private var colorSwatches: some View {
        HStack(spacing: 6) {
            ForEach(BrandCatalog.presetColors, id: \.self) { hex in
                Button {
                    tintHex = hex
                } label: {
                    Circle()
                        .fill(Color(hex: hex))
                        .frame(width: 15, height: 15)
                        .overlay(
                            Circle()
                                .strokeBorder(Color.white, lineWidth: tintHex == hex ? 2 : 0)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Helpers

    private func populateInitialValues() {
        if let existing {
            name = existing.name
            amountText = String(format: "%.\(existing.currency.fractionDigits)f", existing.amount)
            currency = existing.currency
            cycle = existing.cycle
            startDate = existing.startDate
            iconKind = existing.icon.kind
            iconValue = existing.icon.value
            tintHex = existing.icon.tintHex
            if existing.icon.kind == .favicon {
                domainInput = existing.icon.value
            }
            reminderSelection = existing.reminderDaysBefore ?? -99
            notes = existing.notes
        } else {
            currency = store.settings.baseCurrency
            startDate = defaultDate ?? Date()
        }
    }

    private func applyTemplate(_ tpl: BrandTemplate) {
        name = tpl.name
        amountText = String(format: "%.\(tpl.defaultCurrency.fractionDigits)f", tpl.defaultPrice)
        currency = tpl.defaultCurrency
        cycle = tpl.defaultCycle
        iconKind = tpl.icon.kind
        iconValue = tpl.icon.value
        tintHex = tpl.icon.tintHex
        domainInput = tpl.domain
    }

    private func saveForm() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            errorMessage = l10n.errorEmptyName
            return
        }
        guard let amount = Double(amountText.replacingOccurrences(of: ",", with: "")), amount >= 0 else {
            errorMessage = l10n.errorInvalidAmount
            return
        }

        let reminderDays: Int? = (reminderSelection == -99) ? nil : reminderSelection
        let now = Date()

        let subscription = Subscription(
            id: existing?.id ?? UUID(),
            name: trimmedName,
            amount: amount,
            currency: currency,
            cycle: cycle,
            startDate: startDate,
            icon: currentIconSpec,
            reminderDaysBefore: reminderDays,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            isActive: existing?.isActive ?? true,
            createdAt: existing?.createdAt ?? now,
            updatedAt: now,
            deletedAt: nil
        )

        store.upsertSubscription(subscription)
        store.activePanel = .calendar
    }
}
