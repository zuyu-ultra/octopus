import AppKit
import SwiftUI

enum OctopusLogoRenderer {
    /// Renders a crisp minimalist octopus template NSImage for the macOS menu bar.
    /// `isTemplate = true` ensures macOS automatically tints it black/white for light/dark menu bars.
    @MainActor
    static func menuBarImage(pointSize: CGFloat = 18) -> NSImage {
        let size = NSSize(width: pointSize, height: pointSize)
        let image = NSImage(size: size, flipped: false) { rect in
            let w = rect.width
            let h = rect.height

            NSColor.black.setFill()
            NSColor.black.setStroke()

            // Octopus dome head (upper center)
            let headRect = NSRect(x: w * 0.21, y: h * 0.37, width: w * 0.58, height: h * 0.52)
            let headPath = NSBezierPath(roundedRect: headRect, xRadius: w * 0.29, yRadius: h * 0.26)
            headPath.fill()

            // Cut out two cute eyes using destinationOut compositing
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current?.compositingOperation = .destinationOut
            let eyeSize = w * 0.115
            let leftEye = NSBezierPath(ovalIn: NSRect(x: w * 0.35, y: h * 0.55, width: eyeSize, height: eyeSize))
            let rightEye = NSBezierPath(ovalIn: NSRect(x: w * 0.535, y: h * 0.55, width: eyeSize, height: eyeSize))
            leftEye.fill()
            rightEye.fill()
            NSGraphicsContext.restoreGraphicsState()

            // 5 cute curled tentacles extending from bottom of head
            let tentacleWidth = w * 0.105
            func drawTentacle(start: NSPoint, control: NSPoint, end: NSPoint) {
                let p = NSBezierPath()
                p.lineWidth = tentacleWidth
                p.lineCapStyle = .round
                p.move(to: start)
                p.curve(to: end, controlPoint1: control, controlPoint2: NSPoint(x: end.x, y: control.y))
                p.stroke()
            }

            // Far-left tentacle (curls outward left)
            drawTentacle(
                start: NSPoint(x: w * 0.27, y: h * 0.45),
                control: NSPoint(x: w * 0.18, y: h * 0.28),
                end: NSPoint(x: w * 0.12, y: h * 0.19)
            )
            // Mid-left tentacle
            drawTentacle(
                start: NSPoint(x: w * 0.38, y: h * 0.42),
                control: NSPoint(x: w * 0.34, y: h * 0.22),
                end: NSPoint(x: w * 0.29, y: h * 0.13)
            )
            // Center tentacle
            drawTentacle(
                start: NSPoint(x: w * 0.50, y: h * 0.41),
                control: NSPoint(x: w * 0.50, y: h * 0.24),
                end: NSPoint(x: w * 0.50, y: h * 0.12)
            )
            // Mid-right tentacle
            drawTentacle(
                start: NSPoint(x: w * 0.62, y: h * 0.42),
                control: NSPoint(x: w * 0.66, y: h * 0.22),
                end: NSPoint(x: w * 0.71, y: h * 0.13)
            )
            // Far-right tentacle (curls outward right)
            drawTentacle(
                start: NSPoint(x: w * 0.73, y: h * 0.45),
                control: NSPoint(x: w * 0.82, y: h * 0.28),
                end: NSPoint(x: w * 0.88, y: h * 0.19)
            )

            return true
        }
        image.isTemplate = true
        return image
    }
}
