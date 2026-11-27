import SwiftUI
import OctopusCore

@main
struct OctopusMenuBarApp: App {
    @State private var store = SubscriptionViewModel()

    var body: some Scene {
        MenuBarExtra {
            RootPopoverView(store: store)
                .preferredColorScheme(store.preferredColorScheme)
        } label: {
            Image(systemName: "calendar.badge.clock")
        }
        .menuBarExtraStyle(.window)
    }
}

struct RootPopoverView: View {
    @Bindable var store: SubscriptionViewModel

    var body: some View {
        Group {
            switch store.activePanel {
            case .calendar:
                CalendarPopoverView(store: store)
            case .dayDetail(let date):
                DayDetailView(store: store, date: date)
            case .editor(let existing, let defaultDate):
                SubscriptionEditorView(store: store, existing: existing, defaultDate: defaultDate)
            case .search:
                SearchSubscriptionsView(store: store)
            case .insights:
                InsightsView(store: store)
            case .settings:
                SettingsView(store: store)
            }
        }
        .animation(.easeInOut(duration: 0.16), value: store.activePanel)
    }
}
