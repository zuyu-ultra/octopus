import SwiftUI
import OctopusCore

struct SearchSubscriptionsView: View {
    @Bindable var store: SubscriptionViewModel
    @Environment(\.colorScheme) private var colorScheme
    private var l10n: L10n { store.l10n }

    @State private var query: String = ""
    @State private var selectedCycle: BillingCycle? = nil
    @State private var selectedCurrency: CurrencyCode? = nil

    private var filteredSubscriptions: [Subscription] {
        store.activeSubscriptions
            .filter { sub in
                if let selectedCycle, sub.cycle != selectedCycle { return false }
                if let selectedCurrency, sub.currency != selectedCurrency { return false }
                let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
                if q.isEmpty { return true }
                return sub.name.localizedCaseInsensitiveContains(q)
                    || sub.notes.localizedCaseInsensitiveContains(q)
                    || sub.currency.rawValue.localizedCaseInsensitiveContains(q)
            }
            .sorted { a, b in
                let da = store.engine.daysUntilNextBilling(for: a) ?? Int.max
                let db = store.engine.daysUntilNextBilling(for: b) ?? Int.max
                if da != db { return da < db }
                return a.name.localizedCaseInsensitiveCompare(b.name) == .orderedAscending
            }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                backButton
                Text(l10n.allSubscriptionsTitle(filteredSubscriptions.count))
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                Spacer()
                Button {
                    store.activePanel = .editor(nil, defaultDate: Date())
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 23)
                        .background(Capsule().fill(OctopusTheme.accentOrange))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12)
            .padding(.top, 11)
            .padding(.bottom, 9)

            VStack(spacing: 9) {
                HStack(spacing: 7) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 11.5))
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    TextField(l10n.searchPlaceholder, text: $query)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))
                    if !query.isEmpty {
                        Button { query = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 11.5))
                                .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 6.5)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(OctopusTheme.dayCellBackground(colorScheme))
                )

                HStack(spacing: 5) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            filterChip(title: l10n.filterAll, active: selectedCycle == nil) { selectedCycle = nil }
                            ForEach(BillingCycle.allCases) { item in
                                filterChip(title: l10n.cycleName(item), active: selectedCycle == item) { selectedCycle = item }
                            }
                        }
                    }
                    Picker("", selection: $selectedCurrency) {
                        Text(l10n.allCurrencies).tag(CurrencyCode?.none)
                        ForEach(CurrencyCode.allCases) { code in
                            Text(code.rawValue).tag(CurrencyCode?.some(code))
                        }
                    }
                    .labelsHidden()
                    .frame(width: 74)
                }

                if filteredSubscriptions.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 24))
                            .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                        Text(l10n.noMatchingSubscriptions)
                            .font(.system(size: 12))
                            .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    }
                    .frame(maxWidth: .infinity)
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 6) {
                            ForEach(filteredSubscriptions) { sub in
                                searchRow(sub)
                            }
                        }
                    }
                }
            }
            .padding(10)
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
    }

    private func searchRow(_ sub: Subscription) -> some View {
        let days = store.engine.daysUntilNextBilling(for: sub)
        let nextDate = store.engine.nextBillingDate(for: sub)

        return HStack(spacing: 9) {
            ServiceIconView(icon: sub.icon, name: sub.name, size: 24)
                .padding(5)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(OctopusTheme.dayCellBackground(colorScheme))
                )

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text(sub.name)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                        .lineLimit(1)
                    Circle()
                        .fill(OctopusTheme.cycleColor(sub.cycle))
                        .frame(width: 4.5, height: 4.5)
                }
                if let days {
                    Text(l10n.daysUntilRenewal(days))
                        .font(.system(size: 10.5))
                        .foregroundStyle(days <= 3 ? OctopusTheme.accentOrange : OctopusTheme.secondaryText(colorScheme))
                }
            }

            Spacer(minLength: 4)

            VStack(alignment: .trailing, spacing: 1) {
                Text(store.formattedPrice(for: sub))
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                Text(l10n.cycleName(sub.cycle))
                    .font(.system(size: 9.5))
                    .foregroundStyle(OctopusTheme.mutedText(colorScheme))
            }

            if let nextDate {
                Button {
                    store.jumpToMonth(containing: nextDate)
                } label: {
                    Image(systemName: "calendar")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                        .frame(width: 22, height: 22)
                        .background(Circle().fill(OctopusTheme.dayCellBackground(colorScheme)))
                }
                .buttonStyle(.plain)
                .help(l10n.locateInCalendar)
            }

            Button {
                store.activePanel = .editor(sub, defaultDate: nil)
            } label: {
                Image(systemName: "pencil")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    .frame(width: 22, height: 22)
                    .background(Circle().fill(OctopusTheme.dayCellBackground(colorScheme)))
            }
            .buttonStyle(.plain)
            .help(l10n.edit)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(OctopusTheme.dayCellBackground(colorScheme).opacity(0.6))
        )
    }

    private func filterChip(title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(active ? .white : OctopusTheme.secondaryText(colorScheme))
                .padding(.horizontal, 9)
                .padding(.vertical, 3.5)
                .background(
                    Capsule().fill(active ? OctopusTheme.accentOrange : OctopusTheme.dayCellBackground(colorScheme))
                )
        }
        .buttonStyle(.plain)
    }

    private var backButton: some View {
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
    }
}
