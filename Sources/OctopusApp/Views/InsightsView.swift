import SwiftUI
import OctopusCore

struct InsightsView: View {
    @Bindable var store: SubscriptionViewModel
    @Environment(\.colorScheme) private var colorScheme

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

                Text("即将到期与花费洞察")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 10)

            VStack(spacing: 12) {
                // KPI Cards
                HStack(spacing: 8) {
                    kpiCard(
                        title: "月均折算支出",
                        value: store.converter.format(amount: insights.normalizedMonthlyTotal, currency: store.settings.baseCurrency),
                        subtitle: "共 \(insights.activeCount) 个活跃订阅"
                    )
                    kpiCard(
                        title: "预计全年支出",
                        value: store.converter.format(amount: insights.yearlyTotal, currency: store.settings.baseCurrency),
                        subtitle: "主币种 \(store.settings.baseCurrency.rawValue)"
                    )
                }

                // Monthly vs Yearly ratio bar
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("周期支出占比")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                        Spacer()
                        Text("按月 \(Int(round(insights.monthlyShareRatio * 100)))% · 按年 \(Int(round((1 - insights.monthlyShareRatio) * 100)))%")
                            .font(.system(size: 10.5, design: .monospaced))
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
                    .frame(height: 7)
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(OctopusTheme.dayCellBackground(colorScheme))
                )

                // Upcoming 30 days list
                VStack(alignment: .leading, spacing: 6) {
                    Text("未来 30 天即将扣费 / 刷新")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))

                    if insights.upcomingRenewals.isEmpty {
                        Text("未来 30 天内暂无即将到期的订阅")
                            .font(.system(size: 12))
                            .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 24)
                    } else {
                        ScrollView {
                            VStack(spacing: 6) {
                                ForEach(insights.upcomingRenewals) { item in
                                    upcomingRow(item)
                                }
                            }
                        }
                        .frame(maxHeight: 210)
                    }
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

    private func kpiCard(title: String, value: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .monospaced))
                .foregroundStyle(OctopusTheme.primaryText(colorScheme))
            Text(subtitle)
                .font(.system(size: 10))
                .foregroundStyle(OctopusTheme.mutedText(colorScheme))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(OctopusTheme.dayCellBackground(colorScheme))
        )
    }

    private func upcomingRow(_ item: UpcomingRenewal) -> some View {
        let urgent = item.daysUntil <= 3
        let dateFormatter: DateFormatter = {
            let f = DateFormatter()
            f.dateFormat = "M月d日"
            return f
        }()

        return Button {
            store.activePanel = .editor(item.subscription, defaultDate: nil)
        } label: {
            HStack(spacing: 10) {
                ServiceIconView(icon: item.subscription.icon, name: item.subscription.name, size: 24)
                    .padding(4)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(OctopusTheme.innerCardBackground(colorScheme))
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.subscription.name)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                    Text("\(dateFormatter.string(from: item.nextBillingDate)) · \(item.subscription.cycle.displayName)")
                        .font(.system(size: 10.5))
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                }

                Spacer()

                Text(store.formattedPrice(for: item.subscription))
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))

                Text(item.daysUntil == 0 ? "今天" : "\(item.daysUntil) 天后")
                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    .foregroundStyle(urgent ? .white : OctopusTheme.secondaryText(colorScheme))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(urgent ? OctopusTheme.accentOrange : OctopusTheme.innerCardBackground(colorScheme))
                    )
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(OctopusTheme.dayCellBackground(colorScheme).opacity(0.65))
            )
        }
        .buttonStyle(.plain)
    }
}
