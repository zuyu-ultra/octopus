import AppKit
import SwiftUI

enum OctopusLogoRenderer {
    /// Renders a crisp minimalist octopus template NSImage for the macOS menu bar.
    /// Uses a bulbous mantle with a neck pinch and 6 sprawling, upward-curling tentacles
    /// so it reads unmistakably as an octopus at 18pt in both light and dark menu bars.
    @MainActor
    static func menuBarImage(pointSize: CGFloat = 18) -> NSImage {
        let size = NSSize(width: pointSize, height: pointSize)
        let image = NSImage(size: size, flipped: false) { rect in
            let w = rect.width
            let h = rect.height

            // Convert top-down 0...100 coordinates into AppKit bottom-up coordinates
            func pt(_ x: CGFloat, _ y: CGFloat) -> NSPoint {
                NSPoint(x: w * (x / 100.0), y: h * (1.0 - y / 100.0))
            }

            NSColor.black.setFill()
            NSColor.black.setStroke()

            // Bulbous octopus head (mantle) with subtle neck pinch
            let head = NSBezierPath()
            head.move(to: pt(50, 11))
            head.curve(to: pt(83, 41), controlPoint1: pt(74, 11), controlPoint2: pt(84, 25))
            head.curve(to: pt(68, 65), controlPoint1: pt(82, 53), controlPoint2: pt(74, 62))
            head.line(to: pt(32, 65))
            head.curve(to: pt(17, 41), controlPoint1: pt(26, 62), controlPoint2: pt(18, 53))
            head.curve(to: pt(50, 11), controlPoint1: pt(16, 25), controlPoint2: pt(26, 11))
            head.close()
            head.fill()

            // Cut out two expressive wide-set oval eyes
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current?.compositingOperation = .destinationOut
            func eyeRect(cx: CGFloat, cy: CGFloat, rx: CGFloat, ry: CGFloat) -> NSRect {
                let p = pt(cx, cy)
                let rw = w * (rx / 100.0)
                let rh = h * (ry / 100.0)
                return NSRect(x: p.x - rw, y: p.y - rh, width: rw * 2, height: rh * 2)
            }
            NSBezierPath(ovalIn: eyeRect(cx: 38.5, cy: 44, rx: 5.2, ry: 6.2)).fill()
            NSBezierPath(ovalIn: eyeRect(cx: 61.5, cy: 44, rx: 5.2, ry: 6.2)).fill()
            NSGraphicsContext.restoreGraphicsState()

            // 6 sprawling, upward-curling tentacles
            let strokeWidth = w * 0.085
            func drawTentacle(_ s: (CGFloat, CGFloat), _ c1: (CGFloat, CGFloat), _ c2: (CGFloat, CGFloat), _ e: (CGFloat, CGFloat)) {
                let p = NSBezierPath()
                p.lineWidth = strokeWidth
                p.lineCapStyle = .round
                p.lineJoinStyle = .round
                p.move(to: pt(s.0, s.1))
                p.curve(to: pt(e.0, e.1), controlPoint1: pt(c1.0, c1.1), controlPoint2: pt(c2.0, c2.1))
                p.stroke()
            }

            // Upper-left outer tentacle curling UP
            drawTentacle((30, 60), (18, 65), (8, 69), (7, 56))
            // Lower-left outer tentacle curling UP-LEFT
            drawTentacle((36, 63), (30, 81), (15, 90), (13, 79))
            // Inner-left tentacle
            drawTentacle((44, 64), (44, 82), (37, 93), (31, 90))
            // Inner-right tentacle
            drawTentacle((56, 64), (56, 82), (63, 93), (69, 90))
            // Lower-right outer tentacle curling UP-RIGHT
            drawTentacle((64, 63), (70, 81), (85, 90), (87, 79))
            // Upper-right outer tentacle curling UP
            drawTentacle((70, 60), (82, 65), (92, 69), (93, 56))

            return true
        }
        image.isTemplate = true
        return image
    }
}
