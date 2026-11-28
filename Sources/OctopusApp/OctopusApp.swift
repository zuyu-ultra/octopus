import AppKit
import SwiftUI
import OctopusCore

@main
struct OctopusMenuBarApp: App {
    @State private var store = SubscriptionViewModel()

    var body: some Scene {
        MenuBarExtra {
            RootPopoverView(store: store)
                .modifier(AppearanceOverrideModifier(appearance: store.settings.appearance))
        } label: {
            Image(nsImage: OctopusLogoRenderer.menuBarImage(pointSize: 18))
                .accessibilityLabel("Octopus 订阅日历")
        }
        .menuBarExtraStyle(.window)
    }
}

/// Applies appearance reliably inside macOS `MenuBarExtra(.window)` by syncing both
/// SwiftUI's environment `colorScheme` and AppKit's `NSApp.appearance`.
private struct AppearanceOverrideModifier: ViewModifier {
    let appearance: AppAppearance
    @Environment(\.colorScheme) private var systemColorScheme

    private var effectiveColorScheme: ColorScheme {
        switch appearance {
        case .system: return systemColorScheme
        case .light: return .light
        case .dark: return .dark
        }
    }

    func body(content: Content) -> some View {
        content
            .environment(\.colorScheme, effectiveColorScheme)
            .preferredColorScheme(appearance == .system ? nil : effectiveColorScheme)
            .onAppear { applyAppKitAppearance() }
            .onChange(of: appearance) { _, _ in applyAppKitAppearance() }
    }

    @MainActor
    private func applyAppKitAppearance() {
        let target: NSAppearance?
        switch appearance {
        case .system: target = nil
        case .light: target = NSAppearance(named: .aqua)
        case .dark: target = NSAppearance(named: .darkAqua)
        }
        NSApp?.appearance = target
        for window in NSApp?.windows ?? [] {
            window.appearance = target
        }
    }
}

struct RootPopoverView: View {
    @Bindable var store: SubscriptionViewModel

    static let popoverWidth: CGFloat = 380
    static let popoverHeight: CGFloat = 424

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
        .frame(width: Self.popoverWidth, height: Self.popoverHeight)
        .animation(.easeInOut(duration: 0.16), value: store.activePanel)
    }
}
