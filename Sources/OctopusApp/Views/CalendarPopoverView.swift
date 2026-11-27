import SwiftUI
import OctopusCore

struct CalendarPopoverView: View {
    @Bindable var store: SubscriptionViewModel
    @Environment(\.colorScheme) private var colorScheme
    @State private var hoveredDayID: String?
    @State private var showTotalPopover = false

    private let weekdays = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        VStack(spacing: 0) {
            headerBar
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 12)

            innerCalendarCard
                .padding(.horizontal, 10)

            footerBar
                .padding(.horizontal, 16)
                .padding(.top, 11)
                .padding(.bottom, 12)
        }
        .background(OctopusTheme.outerBackground(colorScheme))
        .frame(width: 444)
    }

    // MARK: - Top Header

    private var headerBar: some View {
        HStack(spacing: 10) {
            Text(store.displayedMonthTitle)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                .fixedSize()

            Button(action: { store.goToToday() }) {
                Text("Today")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4.5)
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

            HStack(spacing: 2) {
                navIconButton(systemName: "chevron.left", help: "上个月") {
                    store.previousMonth()
                }
                navIconButton(systemName: "chevron.right", help: "下个月") {
                    store.nextMonth()
                }
            }

            Spacer()

            Button(action: {
                store.activePanel = .editor(nil, defaultDate: Date())
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 28)
                    .background(
                        Capsule()
                            .fill(OctopusTheme.accentOrange)
                            .shadow(color: OctopusTheme.accentOrange.opacity(0.32), radius: 5, x: 0, y: 2)
                    )
            }
            .buttonStyle(.plain)
            .help("新增订阅")
        }
    }

    private func navIconButton(systemName: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                .frame(width: 24, height: 24)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(help)
    }

    // MARK: - Inner Calendar Card

    private var innerCalendarCard: some View {
        VStack(spacing: 8) {
            // Weekday pills
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                        .tracking(0.5)
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .background(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(OctopusTheme.weekdayPillBackground(colorScheme))
                        )
                }
            }

            // Day grid
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(store.calendarCells) { cell in
                    dayCellView(cell)
                }
            }

            // Legend & Subscription Count Row
            HStack(spacing: 12) {
                HStack(spacing: 12) {
                    legendDot(color: OctopusTheme.monthlyDot, title: "MONTHLY")
                    legendDot(color: OctopusTheme.yearlyDot, title: "YEARLY")
                }

                Spacer()

                HStack(spacing: 4) {
                    Text("\(store.monthSummary.totalActiveSubscriptions)")
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                    Text("SUBSCRIPTIONS")
                        .font(.system(size: 9.5, weight: .medium))
                        .tracking(0.4)
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    Text("/")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                    Text("\(store.monthSummary.newThisMonthCount)")
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                    Text("NEW")
                        .font(.system(size: 9.5, weight: .medium))
                        .tracking(0.4)
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                }
            }
            .padding(.top, 6)
            .padding(.horizontal, 2)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(OctopusTheme.innerCardBackground(colorScheme))
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.28 : 0.05), radius: 8, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(OctopusTheme.innerCardBorder(colorScheme), lineWidth: 1)
        )
    }

    private func dayCellView(_ cell: CalendarDayCell) -> some View {
        let isHovered = hoveredDayID == cell.id

        return Button {
            if cell.isInCurrentMonth {
                store.activePanel = .dayDetail(cell.date)
            }
        } label: {
            ZStack(alignment: .topTrailing) {
                // Cell background
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(cellBackground(cell))
                    .overlay {
                        if !cell.isInCurrentMonth {
                            DiagonalStripeView()
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(cellBorder(cell, isHovered: isHovered), lineWidth: cell.isToday ? 1.25 : 1)
                    )

                // Cycle indicator dot(s) in top-right corner
                if !cell.subscriptions.isEmpty {
                    HStack(spacing: 2) {
                        if cell.hasMonthly {
                            Circle()
                                .fill(OctopusTheme.monthlyDot)
                                .frame(width: 5, height: 5)
                        }
                        if cell.hasYearly {
                            Circle()
                                .fill(OctopusTheme.yearlyDot)
                                .frame(width: 5, height: 5)
                        }
                    }
                    .padding(.top, 5)
                    .padding(.trailing, 5)
                }

                // Day number + icons
                VStack(spacing: 4) {
                    Text("\(cell.dayNumber)")
                        .font(.system(size: 11, weight: cell.isToday ? .bold : .medium, design: .monospaced))
                        .foregroundStyle(dayNumberColor(cell))
                        .padding(.top, 5)

                    Spacer(minLength: 0)

                    if !cell.subscriptions.isEmpty {
                        cellIconsView(cell.subscriptions)
                            .padding(.bottom, 6)
                    } else {
                        Spacer(minLength: 0)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(height: 56)
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            hoveredDayID = hovering ? cell.id : (hoveredDayID == cell.id ? nil : hoveredDayID)
        }
    }

    @ViewBuilder
    private func cellIconsView(_ subs: [Subscription]) -> some View {
        if subs.count == 1, let first = subs.first {
            ServiceIconView(icon: first.icon, name: first.name, size: 22)
        } else if subs.count == 2 {
            HStack(spacing: -4) {
                ServiceIconView(icon: subs[0].icon, name: subs[0].name, size: 18)
                ServiceIconView(icon: subs[1].icon, name: subs[1].name, size: 18)
            }
        } else if let first = subs.first {
            HStack(spacing: 2) {
                ServiceIconView(icon: first.icon, name: first.name, size: 17)
                Text("+\(subs.count - 1)")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                    .padding(.horizontal, 3.5)
                    .padding(.vertical, 1)
                    .background(
                        Capsule()
                            .fill(OctopusTheme.weekdayPillBackground(colorScheme))
                    )
            }
        }
    }

    private func cellBackground(_ cell: CalendarDayCell) -> Color {
        if cell.isToday {
            return OctopusTheme.todayCellBackground(colorScheme)
        }
        if !cell.isInCurrentMonth {
            return OctopusTheme.outOfMonthCellBackground(colorScheme)
        }
        return OctopusTheme.dayCellBackground(colorScheme)
    }

    private func cellBorder(_ cell: CalendarDayCell, isHovered: Bool) -> Color {
        if cell.isToday {
            return OctopusTheme.todayCellBorder(colorScheme)
        }
        if isHovered && cell.isInCurrentMonth {
            return OctopusTheme.dayCellHoverBorder(colorScheme)
        }
        return Color.clear
    }

    private func dayNumberColor(_ cell: CalendarDayCell) -> Color {
        if cell.isToday {
            return OctopusTheme.accentOrange
        }
        if !cell.isInCurrentMonth {
            return OctopusTheme.mutedText(colorScheme)
        }
        return OctopusTheme.secondaryText(colorScheme)
    }

    private func legendDot(color: Color, title: String) -> some View {
        HStack(spacing: 5) {
            Circle()
                .fill(color)
                .frame(width: 5.5, height: 5.5)
            Text(title)
                .font(.system(size: 9.5, weight: .medium))
                .tracking(0.4)
                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
        }
    }

    // MARK: - Bottom Footer Bar

    private var footerBar: some View {
        HStack(spacing: 6) {
            Menu {
                Button("偏好设置与汇率...") {
                    store.activePanel = .settings
                }
                Button("切换外观（当前：\(store.settings.appearance.displayName)）") {
                    store.cycleAppearance()
                }
                Divider()
                Button("退出 Octopus") {
                    NSApplication.shared.terminate(nil)
                }
            } label: {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    .frame(width: 26, height: 26)
                    .contentShape(Circle())
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .help("更多与设置")

            footerIconButton(systemName: "magnifyingglass", help: "搜索与筛选订阅") {
                store.activePanel = .search
            }
            footerIconButton(systemName: "arrow.down.to.line", help: "导入 / 导出备份") {
                store.activePanel = .settings
            }
            footerIconButton(systemName: "sparkles", help: "即将到期与花费洞察") {
                store.activePanel = .insights
            }

            Spacer()

            Button {
                showTotalPopover.toggle()
            } label: {
                HStack(spacing: 5) {
                    Text("MONTHLY TOTAL:")
                        .font(.system(size: 10, weight: .medium))
                        .tracking(0.4)
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    Text(store.formattedMonthlyTotal())
                        .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                }
            }
            .buttonStyle(.plain)
            .popover(isPresented: $showTotalPopover, arrowEdge: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("费用概览（主币种 \(store.settings.baseCurrency.rawValue)）")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                    HStack {
                        Text("月均折算")
                        Spacer()
                        Text(store.formattedMonthlyTotal())
                            .fontWeight(.semibold)
                            .monospacedDigit()
                    }
                    HStack {
                        Text("本月实际应付")
                        Spacer()
                        Text(store.formattedDueThisMonth())
                            .fontWeight(.semibold)
                            .monospacedDigit()
                    }
                    HStack {
                        Text("预计全年总计")
                        Spacer()
                        Text(store.converter.format(amount: store.monthSummary.yearlyTotal, currency: store.settings.baseCurrency))
                            .fontWeight(.semibold)
                            .monospacedDigit()
                    }
                }
                .font(.system(size: 12))
                .padding(12)
                .frame(width: 220)
            }
        }
    }

    private func footerIconButton(systemName: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                .frame(width: 26, height: 26)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(help)
    }
}
