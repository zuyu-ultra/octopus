import SwiftUI
import OctopusCore

struct InsightsView: View {
    @Bindable var store: SubscriptionViewModel
    @Environment(\.colorScheme) private var colorScheme
    private var l10n: L10n { store.l10n }

    private let insightsEngine = InsightsEngine()

    private var insights: SpendInsights {
        insightsEngine.computeInsights(
            subscriptions: store.subscriptions,
            settings: store.settings,
            referenceDate: Date(),
            horizonDays: 30
        )
    }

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

                Text(l10n.insightsTitle)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.top, 11)
            .padding(.bottom, 9)

            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    kpiCard(
                        title: l10n.monthlySpendCard,
                        value: store.converter.format(amount: insights.normalizedMonthlyTotal, currency: store.settings.baseCurrency),
                        subtitle: l10n.activeCountSubtitle(insights.activeCount)
                    )
                    kpiCard(
                        title: l10n.yearlySpendCard,
                        value: store.converter.format(amount: insights.yearlyTotal, currency: store.settings.baseCurrency),
                        subtitle: l10n.baseCurrencySubtitle(store.settings.baseCurrency)
                    )
                }

                VStack(alignment: .leading, spacing: 5) {
                    let mPct = Int(round(insights.monthlyShareRatio * 100))
                    HStack {
                        Text(l10n.cycleBreakdown)
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                        Spacer()
                        Text(l10n.cycleShareText(monthlyPct: mPct, yearlyPct: 100 - mPct))
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                    }

                    GeometryReader { geo in
                        HStack(spacing: 2) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(OctopusTheme.monthlyDot)
                                .frame(width: max(0, geo.size.width * insights.monthlyShareRatio))
                            RoundedRectangle(cornerRadius: 4)
                                .fill(OctopusTheme.yearlyDot)
                        }
                    }
                    .frame(height: 6)
                }
                .padding(9)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(OctopusTheme.dayCellBackground(colorScheme))
                )

                VStack(alignment: .leading, spacing: 6) {
                    Text(l10n.upcoming30Days)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))

                    if insights.upcomingRenewals.isEmpty {
                        Spacer()
                        Text(l10n.noUpcoming30Days)
                            .font(.system(size: 12))
                            .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                            .frame(maxWidth: .infinity)
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(spacing: 6) {
                                ForEach(insights.upcomingRenewals) { item in
                                    upcomingRow(item)
                                }
                            }
                        }
                    }
                }
                .frame(maxHeight: .infinity)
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

    private func kpiCard(title: String, value: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(subtitle)
                .font(.system(size: 9.5))
                .foregroundStyle(OctopusTheme.mutedText(colorScheme))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(9)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(OctopusTheme.dayCellBackground(colorScheme))
        )
    }

    private func upcomingRow(_ item: UpcomingRenewal) -> some View {
        let urgent = item.daysUntil <= 3

        return Button {
            store.activePanel = .editor(item.subscription, defaultDate: nil)
        } label: {
            HStack(spacing: 9) {
                ServiceIconView(icon: item.subscription.icon, name: item.subscription.name, size: 22)
                    .padding(4)
                    .background(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(OctopusTheme.innerCardBackground(colorScheme))
                    )

                VStack(alignment: .leading, spacing: 1.5) {
                    Text(item.subscription.name)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                        .lineLimit(1)
                    Text("\(l10n.shortMonthDay(for: item.nextBillingDate)) · \(l10n.cycleName(item.subscription.cycle))")
                        .font(.system(size: 10))
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                }

                Spacer(minLength: 4)

                Text(store.formattedPrice(for: item.subscription))
                    .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))

                Text(l10n.countdownBadge(item.daysUntil))
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(urgent ? .white : OctopusTheme.secondaryText(colorScheme))
                    .padding(.horizontal, 6.5)
                    .padding(.vertical, 2.5)
                    .background(
                        Capsule()
                            .fill(urgent ? OctopusTheme.accentOrange : OctopusTheme.innerCardBackground(colorScheme))
                    )
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6.5)
            .background(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(OctopusTheme.dayCellBackground(colorScheme).opacity(0.65))
            )
        }
        .buttonStyle(.plain)
    }
}
