import SwiftUI
import OctopusCore

struct DayDetailView: View {
    @Bindable var store: SubscriptionViewModel
    let date: Date

    @Environment(\.colorScheme) private var colorScheme

    private var daySubscriptions: [Subscription] {
        store.subscriptions(on: date)
    }

    private var dateTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 EEEE"
        return formatter.string(from: date)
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
                    .background(
                        Capsule()
                            .fill(OctopusTheme.pillButtonBackground(colorScheme))
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(OctopusTheme.pillButtonBorder(colorScheme), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)

                Text(dateTitle)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                    .lineLimit(1)

                Spacer()

                Button {
                    store.activePanel = .editor(nil, defaultDate: date)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 24)
                        .background(Capsule().fill(OctopusTheme.accentOrange))
                }
                .buttonStyle(.plain)
                .help("在这一天新增订阅")
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 12)

            // Body card
            VStack(spacing: 10) {
                if daySubscriptions.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: 28))
                            .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                        Text("当天没有到期的会员订阅")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                        Button("在这一天添加订阅") {
                            store.activePanel = .editor(nil, defaultDate: date)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(OctopusTheme.accentOrange)
                        .controlSize(.small)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 36)
                } else {
                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(daySubscriptions) { sub in
                                subscriptionRow(sub)
                            }
                        }
                    }
                    .frame(maxHeight: 320)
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

    private func subscriptionRow(_ sub: Subscription) -> some View {
        HStack(spacing: 12) {
            ServiceIconView(icon: sub.icon, name: sub.name, size: 32)
                .padding(6)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(OctopusTheme.dayCellBackground(colorScheme))
                )

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(sub.name)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                    cyclePill(sub.cycle)
                }
                if !sub.notes.isEmpty {
                    Text(sub.notes)
                        .font(.system(size: 11))
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                        .lineLimit(1)
                } else if let days = store.engine.daysUntilNextBilling(for: sub) {
                    Text(days == 0 ? "今天扣费/刷新" : "距下次刷新还有 \(days) 天")
                        .font(.system(size: 11))
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(store.formattedPrice(for: sub))
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                if let converted = store.formattedConvertedPrice(for: sub) {
                    Text(converted)
                        .font(.system(size: 10.5, design: .monospaced))
                        .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                }
            }

            HStack(spacing: 4) {
                Button {
                    store.activePanel = .editor(sub, defaultDate: nil)
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(OctopusTheme.dayCellBackground(colorScheme)))
                }
                .buttonStyle(.plain)
                .help("编辑")

                Button {
                    store.deleteSubscription(id: sub.id)
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.red.opacity(0.85))
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(OctopusTheme.dayCellBackground(colorScheme)))
                }
                .buttonStyle(.plain)
                .help("删除")
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(OctopusTheme.dayCellBackground(colorScheme).opacity(0.65))
        )
    }

    private func cyclePill(_ cycle: BillingCycle) -> some View {
        let color = cycle == .monthly ? OctopusTheme.monthlyDot : OctopusTheme.yearlyDot
        return Text(cycle.displayName)
            .font(.system(size: 9.5, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Capsule().fill(color.opacity(0.14)))
    }
}
