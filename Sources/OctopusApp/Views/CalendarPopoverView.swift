import SwiftUI
import OctopusCore

struct CalendarPopoverView: View {
    @Bindable var store: SubscriptionViewModel
    @Environment(\.colorScheme) private var colorScheme
    @State private var hoveredDayID: String?
    @State private var showTotalPopover = false

    private var l10n: L10n { store.l10n }
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4.5), count: 7)

    var body: some View {
        VStack(spacing: 0) {
            headerBar
                .padding(.horizontal, 12)
                .padding(.top, 11)
                .padding(.bottom, 9)

            innerCalendarCard
                .padding(.horizontal, 8)
                .frame(maxHeight: .infinity)

            footerBar
                .padding(.horizontal, 12)
                .padding(.top, 8)
                .padding(.bottom, 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(OctopusTheme.outerBackground(colorScheme))
    }

    // MARK: - Top Header

    private var headerBar: some View {
        HStack(spacing: 7) {
            Text(store.displayedMonthTitle)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                .fixedSize()

            Button(action: { store.goToToday() }) {
                Text(l10n.today)
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3.5)
                    .background(
                        Capsule()
                            .fill(OctopusTheme.pillButtonBackground(colorScheme))
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(OctopusTheme.pillButtonBorder(colorScheme), lineWidth: 0.9)
                    )
            }
            .buttonStyle(.plain)

            HStack(spacing: 1) {
                navIconButton(systemName: "chevron.left", help: l10n.previousMonth) {
                    store.previousMonth()
                }
                navIconButton(systemName: "chevron.right", help: l10n.nextMonth) {
                    store.nextMonth()
                }
            }

            Spacer()

            Button(action: {
                store.activePanel = .editor(nil, defaultDate: Date())
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 23)
                    .background(
                        Capsule()
                            .fill(OctopusTheme.accentOrange)
                            .shadow(color: OctopusTheme.accentOrange.opacity(0.32), radius: 4, x: 0, y: 1.5)
                    )
            }
            .buttonStyle(.plain)
            .help(l10n.addSubscription)
        }
    }

    private func navIconButton(systemName: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                .frame(width: 20, height: 20)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(help)
    }

    // MARK: - Inner Calendar Card

    private var innerCalendarCard: some View {
        VStack(spacing: 6) {
            // Weekday pills
            LazyVGrid(columns: columns, spacing: 4.5) {
                ForEach(l10n.weekdays, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 8.5, weight: .semibold, design: .rounded))
                        .tracking(0.4)
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 3.5)
                        .background(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(OctopusTheme.weekdayPillBackground(colorScheme))
                        )
                }
            }

            // Day grid
            let cells = store.calendarCells
            let cellHeight: CGFloat = cells.count > 35 ? 39 : 46
            LazyVGrid(columns: columns, spacing: 4.5) {
                ForEach(cells) { cell in
                    dayCellView(cell, height: cellHeight)
                }
            }

            Spacer(minLength: 0)

            // Legend & Subscription Count Row
            HStack(spacing: 8) {
                HStack(spacing: 9) {
                    legendDot(color: OctopusTheme.monthlyDot, title: l10n.monthlyLegend)
                    legendDot(color: OctopusTheme.yearlyDot, title: l10n.yearlyLegend)
                }

                Spacer()

                HStack(spacing: 3) {
                    Text("\(store.monthSummary.totalActiveSubscriptions)")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                    Text(l10n.subscriptionsLabel)
                        .font(.system(size: 8.5, weight: .medium))
                        .tracking(0.3)
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    Text("/")
                        .font(.system(size: 9, weight: .regular))
                        .foregroundStyle(OctopusTheme.mutedText(colorScheme))
                    Text("\(store.monthSummary.newThisMonthCount)")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                    Text(l10n.newLabel)
                        .font(.system(size: 8.5, weight: .medium))
                        .tracking(0.3)
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                }
            }
            .padding(.top, 2)
            .padding(.horizontal, 2)
        }
        .padding(9)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(OctopusTheme.innerCardBackground(colorScheme))
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.30 : 0.05), radius: 6, x: 0, y: 1.5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(OctopusTheme.innerCardBorder(colorScheme), lineWidth: 0.9)
        )
    }

    private func dayCellView(_ cell: CalendarDayCell, height: CGFloat) -> some View {
        let isHovered = hoveredDayID == cell.id

        return Button {
            if cell.isInCurrentMonth {
                store.activePanel = .dayDetail(cell.date)
            }
        } label: {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 8.5, style: .continuous)
                    .fill(cellBackground(cell))
                    .overlay {
                        if !cell.isInCurrentMonth {
                            DiagonalStripeView()
                                .clipShape(RoundedRectangle(cornerRadius: 8.5, style: .continuous))
                        }
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 8.5, style: .continuous)
                            .strokeBorder(cellBorder(cell, isHovered: isHovered), lineWidth: cell.isToday ? 1.15 : 0.9)
                    )

                if !cell.subscriptions.isEmpty {
                    HStack(spacing: 1.5) {
                        if cell.hasMonthly {
                            Circle()
                                .fill(OctopusTheme.monthlyDot)
                                .frame(width: 4.5, height: 4.5)
                        }
                        if cell.hasYearly {
                            Circle()
                                .fill(OctopusTheme.yearlyDot)
                                .frame(width: 4.5, height: 4.5)
                        }
                    }
                    .padding(.top, 4)
                    .padding(.trailing, 4)
                }

                VStack(spacing: 2) {
                    Text("\(cell.dayNumber)")
                        .font(.system(size: 10, weight: cell.isToday ? .bold : .medium, design: .monospaced))
                        .foregroundStyle(dayNumberColor(cell))
                        .padding(.top, 4)

                    Spacer(minLength: 0)

                    if !cell.subscriptions.isEmpty {
                        cellIconsView(cell.subscriptions)
                            .padding(.bottom, 4.5)
                    } else {
                        Spacer(minLength: 0)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(height: height)
            .contentShape(RoundedRectangle(cornerRadius: 8.5, style: .continuous))
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            hoveredDayID = hovering ? cell.id : (hoveredDayID == cell.id ? nil : hoveredDayID)
        }
    }

    @ViewBuilder
    private func cellIconsView(_ subs: [Subscription]) -> some View {
        if subs.count == 1, let first = subs.first {
            ServiceIconView(icon: first.icon, name: first.name, size: 18)
        } else if subs.count == 2 {
            HStack(spacing: -3) {
                ServiceIconView(icon: subs[0].icon, name: subs[0].name, size: 15)
                ServiceIconView(icon: subs[1].icon, name: subs[1].name, size: 15)
            }
        } else if let first = subs.first {
            HStack(spacing: 1.5) {
                ServiceIconView(icon: first.icon, name: first.name, size: 14)
                Text("+\(subs.count - 1)")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                    .padding(.horizontal, 3)
                    .padding(.vertical, 0.5)
                    .background(
                        Capsule()
                            .fill(OctopusTheme.weekdayPillBackground(colorScheme))
                    )
            }
        }
    }

    private func cellBackground(_ cell: CalendarDayCell) -> Color {
        if cell.isToday { return OctopusTheme.todayCellBackground(colorScheme) }
        if !cell.isInCurrentMonth { return OctopusTheme.outOfMonthCellBackground(colorScheme) }
        return OctopusTheme.dayCellBackground(colorScheme)
    }

    private func cellBorder(_ cell: CalendarDayCell, isHovered: Bool) -> Color {
        if cell.isToday { return OctopusTheme.todayCellBorder(colorScheme) }
        if isHovered && cell.isInCurrentMonth { return OctopusTheme.dayCellHoverBorder(colorScheme) }
        return Color.clear
    }

    private func dayNumberColor(_ cell: CalendarDayCell) -> Color {
        if cell.isToday { return OctopusTheme.accentOrange }
        if !cell.isInCurrentMonth { return OctopusTheme.mutedText(colorScheme) }
        return OctopusTheme.secondaryText(colorScheme)
    }

    private func legendDot(color: Color, title: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 4.5, height: 4.5)
            Text(title)
                .font(.system(size: 8.5, weight: .medium))
                .tracking(0.3)
                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
        }
    }

    // MARK: - Bottom Footer Bar

    private var footerBar: some View {
        HStack(spacing: 4) {
            Menu {
                Button(l10n.preferencesAndRates) {
                    store.activePanel = .settings
                }
                Button(l10n.switchAppearanceMenu(store.settings.appearance)) {
                    store.cycleAppearance()
                }
                Menu(l10n.languageLabel) {
                    ForEach(AppLanguage.allCases) { lang in
                        Button {
                            store.settings.language = lang
                            store.settings.updatedAt = Date()
                            store.save()
                        } label: {
                            if store.settings.language == lang {
                                Label(l10n.languageName(lang), systemImage: "checkmark")
                            } else {
                                Text(l10n.languageName(lang))
                            }
                        }
                    }
                }
                Divider()
                Button(l10n.quitApp) {
                    NSApplication.shared.terminate(nil)
                }
            } label: {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    .frame(width: 22, height: 22)
                    .contentShape(Circle())
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .help(l10n.moreAndSettings)

            footerIconButton(systemName: "magnifyingglass", help: l10n.searchAndFilter) {
                store.activePanel = .search
            }
            footerIconButton(systemName: "arrow.down.to.line", help: l10n.importAndExport) {
                store.activePanel = .settings
            }
            footerIconButton(systemName: "sparkles", help: l10n.upcomingAndInsights) {
                store.activePanel = .insights
            }

            Spacer()

            Button {
                showTotalPopover.toggle()
            } label: {
                HStack(spacing: 4) {
                    Text(l10n.monthlyTotalLabel)
                        .font(.system(size: 9, weight: .medium))
                        .tracking(0.35)
                        .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                    Text(store.formattedMonthlyTotal())
                        .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(OctopusTheme.primaryText(colorScheme))
                }
            }
            .buttonStyle(.plain)
            .popover(isPresented: $showTotalPopover, arrowEdge: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(l10n.spendOverviewTitle(store.settings.baseCurrency))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                    HStack {
                        Text(l10n.monthlyNormalized)
                        Spacer()
                        Text(store.formattedMonthlyTotal())
                            .fontWeight(.semibold)
                            .monospacedDigit()
                    }
                    HStack {
                        Text(l10n.dueThisMonth)
                        Spacer()
                        Text(store.formattedDueThisMonth())
                            .fontWeight(.semibold)
                            .monospacedDigit()
                    }
                    HStack {
                        Text(l10n.estimatedYearly)
                        Spacer()
                        Text(store.converter.format(amount: store.monthSummary.yearlyTotal, currency: store.settings.baseCurrency))
                            .fontWeight(.semibold)
                            .monospacedDigit()
                    }
                }
                .font(.system(size: 11.5))
                .padding(11)
                .frame(width: 220)
            }
        }
    }

    private func footerIconButton(systemName: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(OctopusTheme.secondaryText(colorScheme))
                .frame(width: 22, height: 22)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(help)
    }
}
