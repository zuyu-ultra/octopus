#!/usr/bin/env swift
import AppKit
import Foundation

guard CommandLine.arguments.count >= 2 else {
    fputs("Usage: generate-icon.swift <output-iconset-dir>\n", stderr)
    exit(1)
}

let iconsetURL = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: iconsetURL, withIntermediateDirectories: true)

func renderOctopusAppIcon(pixelSize: Int) -> Data? {
    let s = CGFloat(pixelSize)
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else { return nil }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

    // macOS icon safe inset (~9% padding)
    let pad = s * 0.09
    let cardRect = NSRect(x: pad, y: pad, width: s - pad * 2, height: s - pad * 2)
    let cornerRadius = cardRect.width * 0.225
    let cardPath = NSBezierPath(roundedRect: cardRect, xRadius: cornerRadius, yRadius: cornerRadius)

    // Warm coral-orange gradient matching the app's signature accent
    let gradient = NSGradient(
        starting: NSColor(srgbRed: 1.00, green: 0.48, blue: 0.24, alpha: 1.0),
        ending: NSColor(srgbRed: 0.91, green: 0.29, blue: 0.11, alpha: 1.0)
    )
    gradient?.draw(in: cardPath, angle: -90)

    // Subtle top gloss sheen
    let highlight = NSGradient(
        starting: NSColor.white.withAlphaComponent(0.16),
        ending: NSColor.white.withAlphaComponent(0.0)
    )
    highlight?.draw(in: cardPath, angle: -90)

    // Map top-down 0...128 SVG space into cardRect with comfortable inner margin
    let inset = cardRect.width * 0.04
    let inner = cardRect.insetBy(dx: inset, dy: inset)
    func pt(_ x: CGFloat, _ y: CGFloat) -> NSPoint {
        NSPoint(
            x: inner.minX + inner.width * (x / 128.0),
            y: inner.minY + inner.height * (1.0 - y / 128.0)
        )
    }

    NSColor.white.setFill()
    NSColor.white.setStroke()

    // Bulbous octopus head (mantle) with subtle neck pinch
    let head = NSBezierPath()
    head.move(to: pt(64, 23))
    head.curve(to: pt(94, 51), controlPoint1: pt(86, 23), controlPoint2: pt(95, 36))
    head.curve(to: pt(80, 73), controlPoint1: pt(93, 62), controlPoint2: pt(86, 70))
    head.line(to: pt(48, 73))
    head.curve(to: pt(34, 51), controlPoint1: pt(42, 70), controlPoint2: pt(35, 62))
    head.curve(to: pt(64, 23), controlPoint1: pt(33, 36), controlPoint2: pt(42, 23))
    head.close()
    head.fill()

    // 6 sprawling, upward-curling tentacles
    let strokeWidth = inner.width * (8.2 / 128.0)
    func drawCurledTentacle(
        _ s0: (CGFloat, CGFloat),
        _ c1: (CGFloat, CGFloat), _ c2: (CGFloat, CGFloat), _ m: (CGFloat, CGFloat),
        _ c3: (CGFloat, CGFloat), _ c4: (CGFloat, CGFloat), _ e: (CGFloat, CGFloat)
    ) {
        let p = NSBezierPath()
        p.lineWidth = strokeWidth
        p.lineCapStyle = .round
        p.lineJoinStyle = .round
        p.move(to: pt(s0.0, s0.1))
        p.curve(to: pt(m.0, m.1), controlPoint1: pt(c1.0, c1.1), controlPoint2: pt(c2.0, c2.1))
        p.curve(to: pt(e.0, e.1), controlPoint1: pt(c3.0, c3.1), controlPoint2: pt(c4.0, c4.1))
        p.stroke()
    }

    // Upper-left outer tentacle curling UP
    drawCurledTentacle((46, 69), (35, 73), (22, 77), (20, 65), (19, 60), (23, 57), (26, 59))
    // Lower-left outer tentacle curling UP-LEFT
    drawCurledTentacle((51, 71), (46, 88), (30, 97), (27, 86), (26, 82), (29, 80), (32, 81))
    // Inner-left tentacle
    drawCurledTentacle((58, 72), (58, 89), (51, 103), (44, 100), (41, 99), (41, 95), (43, 94))
    // Inner-right tentacle
    drawCurledTentacle((70, 72), (70, 89), (77, 103), (84, 100), (87, 99), (87, 95), (85, 94))
    // Lower-right outer tentacle
    drawCurledTentacle((77, 71), (82, 88), (98, 97), (101, 86), (102, 82), (99, 80), (96, 81))
    // Upper-right outer tentacle curling UP
    drawCurledTentacle((82, 69), (93, 73), (106, 77), (108, 65), (109, 60), (105, 57), (102, 59))

    // Expressive wide-set oval eyes in matching coral-orange
    NSColor(srgbRed: 0.93, green: 0.33, blue: 0.14, alpha: 1.0).setFill()
    func eyeRect(cx: CGFloat, cy: CGFloat, rx: CGFloat, ry: CGFloat) -> NSRect {
        let p = pt(cx, cy)
        let rw = inner.width * (rx / 128.0)
        let rh = inner.height * (ry / 128.0)
        return NSRect(x: p.x - rw, y: p.y - rh, width: rw * 2, height: rh * 2)
    }
    NSBezierPath(ovalIn: eyeRect(cx: 52.5, cy: 54.5, rx: 4.6, ry: 5.6)).fill()
    NSBezierPath(ovalIn: eyeRect(cx: 75.5, cy: 54.5, rx: 4.6, ry: 5.6)).fill()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
}

let specs: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for (filename, size) in specs {
    guard let png = renderOctopusAppIcon(pixelSize: size) else {
        fputs("Failed to render \(filename)\n", stderr)
        exit(1)
    }
    try png.write(to: iconsetURL.appendingPathComponent(filename))
}
