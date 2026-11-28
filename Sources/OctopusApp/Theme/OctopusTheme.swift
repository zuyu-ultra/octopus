import SwiftUI
import OctopusCore

enum OctopusTheme {
    // Primary accent coral-orange from the reference mockup
    static let accentOrange = Color(hex: "#F9632B")
    static let monthlyDot = Color(hex: "#9B6BFF")
    static let quarterlyDot = Color(hex: "#0EA5E9")
    static let yearlyDot = Color(hex: "#EAB308")
    static let oneTimeDot = Color(hex: "#10B981")

    static func cycleColor(_ cycle: BillingCycle) -> Color {
        switch cycle {
        case .monthly: return monthlyDot
        case .quarterly: return quarterlyDot
        case .yearly: return yearlyDot
        case .oneTime: return oneTimeDot
        }
    }

    static func outerBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#16171A") : Color(hex: "#F3F4F6")
    }

    static func innerCardBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#1E2024") : Color.white
    }

    static func innerCardBorder(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.06)
    }

    static func weekdayPillBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.06) : Color(hex: "#F4F5F7")
    }

    static func dayCellBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#26282D") : Color(hex: "#F7F8FA")
    }

    static func dayCellHoverBorder(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.22) : Color.black.opacity(0.14)
    }

    static func outOfMonthCellBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#1C1E22") : Color(hex: "#FAFAFB")
    }

    static func todayCellBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? accentOrange.opacity(0.18) : Color(hex: "#FFF1EA")
    }

    static func todayCellBorder(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? accentOrange.opacity(0.65) : accentOrange.opacity(0.45)
    }

    static func primaryText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#F3F4F6") : Color(hex: "#18181B")
    }

    static func secondaryText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#9CA3AF") : Color(hex: "#71717A")
    }

    static func mutedText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#6B7280") : Color(hex: "#A1A1AA")
    }

    static func pillButtonBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#26282D") : Color.white
    }

    static func pillButtonBorder(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.12) : Color.black.opacity(0.10)
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: UInt64
        switch cleaned.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (249, 99, 43)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255.0,
            green: Double(g) / 255.0,
            blue: Double(b) / 255.0,
            opacity: 1.0
        )
    }
}

/// Subtle diagonal hatch pattern used for out-of-month calendar cells, matching the reference mockup.
struct DiagonalStripeView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Canvas { context, size in
            let spacing: CGFloat = 7
            let stripeColor = colorScheme == .dark
                ? Color.white.opacity(0.05)
                : Color.black.opacity(0.04)

            var path = Path()
            var x: CGFloat = -size.height
            while x < size.width + size.height {
                path.move(to: CGPoint(x: x, y: size.height))
                path.addLine(to: CGPoint(x: x + size.height, y: 0))
                x += spacing
            }
            context.stroke(path, with: .color(stripeColor), lineWidth: 1)
        }
        .allowsHitTesting(false)
    }
}
