import SwiftUI
import OctopusCore

struct SearchSubscriptionsView: View {
    @Bindable var store: SubscriptionViewModel
    @Environment(\.colorScheme) private var colorScheme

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
            // Header
            HStack(spacing: 10) {
                backButton
                Text("全部订阅（\(filteredSubscriptions.count)）")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                Spacer()
                Button {
                    store.activePanel = .editor(nil, defaultDate: Date())
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 24)
                        .background(Capsule().fill(OctopusTheme.accentOrange))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 10)

            VStack(spacing: 10) {
                // Search box
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 12))
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    TextField("搜索会员名称或备注...", text: $query)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12.5))
                    if !query.isEmpty {
                        Button {
                            query = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 12))
                                .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(OctopusTheme.dayCellBackground(colorScheme))
                )

                // Filter chips
                HStack(spacing: 6) {
                    filterChip(title: "全部", active: selectedCycle == nil) { selectedCycle = nil }
                    filterChip(title: "按月", active: selectedCycle == .monthly) { selectedCycle = .monthly }
                    filterChip(title: "按年", active: selectedCycle == .yearly) { selectedCycle = .yearly }
                    Spacer()
                    Picker("", selection: $selectedCurrency) {
                        Text("全部币种").tag(CurrencyCode?.none)
                        ForEach(CurrencyCode.allCases) { code in
                            Text(code.rawValue).tag(CurrencyCode?.some(code))
                        }
                    }
                    .labelsHidden()
                    .frame(width: 88)
                }

                // Results
                if filteredSubscriptions.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 24))
                            .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                        Text("没有匹配的订阅记录")
                            .font(.system(size: 12.5))
                            .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 36)
                } else {
                    ScrollView {
                        VStack(spacing: 7) {
                            ForEach(filteredSubscriptions) { sub in
                                searchRow(sub)
                            }
                        }
                    }
                    .frame(maxHeight: 310)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(OctopusTheme.innerCardBackground(colorScheme))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(OctopusTheme.innerCardBorder(colorScheme), lineWidth: 1)
            )
            .padding(.horizontal, 10)
            .padding(.bottom, 12)
        }
        .background(OctopusTheme.outerBackground(colorScheme))
        .frame(width: 444)
    }

    private func searchRow(_ sub: Subscription) -> some View {
        let days = store.engine.daysUntilNextBilling(for: sub)
        let nextDate = store.engine.nextBillingDate(for: sub)

        return HStack(spacing: 10) {
            ServiceIconView(icon: sub.icon, name: sub.name, size: 28)
                .padding(5)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(OctopusTheme.dayCellBackground(colorScheme))
                )

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text(sub.name)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                    Circle()
                        .fill(sub.cycle == .monthly ? OctopusTheme.monthlyDot : OctopusTheme.yearlyDot)
                        .frame(width: 5, height: 5)
                }
                if let days {
                    Text(days == 0 ? "今天到期/刷新" : "还有 \(days) 天刷新")
                        .font(.system(size: 11))
                        .foregroundStyle(days <= 3 ? OctopusTheme.accentOrange : OctopusTheme.secondaryText(colorScheme))
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 1) {
                Text(store.formattedPrice(for: sub))
                    .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                Text(sub.cycle.displayName)
                    .font(.system(size: 10))
                    .foregroundStyle(OctopusTheme.mutedText(colorScheme))
            }

            if let nextDate {
                Button {
                    store.jumpToMonth(containing: nextDate)
                } label: {
                    Image(systemName: "calendar")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(OctopusTheme.dayCellBackground(colorScheme)))
                }
                .buttonStyle(.plain)
                .help("在日历中定位")
            }

            Button {
                store.activePanel = .editor(sub, defaultDate: nil)
            } label: {
                Image(systemName: "pencil")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    .frame(width: 24, height: 24)
                    .background(Circle().fill(OctopusTheme.dayCellBackground(colorScheme)))
            }
            .buttonStyle(.plain)
            .help("编辑")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(OctopusTheme.dayCellBackground(colorScheme).opacity(0.6))
        )
    }

    private func filterChip(title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(active ? .white : OctopusTheme.secondaryText(colorScheme))
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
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
    }
}
