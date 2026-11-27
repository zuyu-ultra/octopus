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

    // macOS icon safe inset (~10% padding)
    let pad = s * 0.09
    let cardRect = NSRect(x: pad, y: pad, width: s - pad * 2, height: s - pad * 2)
    let cornerRadius = cardRect.width * 0.225
    let cardPath = NSBezierPath(roundedRect: cardRect, xRadius: cornerRadius, yRadius: cornerRadius)

    // Coral-orange warm gradient matching the app's accent
    let gradient = NSGradient(
        starting: NSColor(srgbRed: 0.99, green: 0.47, blue: 0.24, alpha: 1.0),
        ending: NSColor(srgbRed: 0.93, green: 0.32, blue: 0.14, alpha: 1.0)
    )
    gradient?.draw(in: cardPath, angle: -90)

    // Subtle top gloss highlight
    let highlight = NSGradient(
        starting: NSColor.white.withAlphaComponent(0.18),
        ending: NSColor.white.withAlphaComponent(0.0)
    )
    highlight?.draw(in: cardPath, angle: -90)

    // Crisp white Octopus emblem centered inside card
    let w = cardRect.width
    let h = cardRect.height
    let ox = cardRect.minX
    let oy = cardRect.minY

    NSColor.white.setFill()
    NSColor.white.setStroke()

    // Dome head
    let headRect = NSRect(x: ox + w * 0.23, y: oy + h * 0.41, width: w * 0.54, height: h * 0.44)
    let headPath = NSBezierPath(roundedRect: headRect, xRadius: w * 0.27, yRadius: h * 0.22)
    headPath.fill()

    // Cute eyes (coral-orange matching background)
    NSColor(srgbRed: 0.95, green: 0.36, blue: 0.16, alpha: 1.0).setFill()
    let eyeSize = w * 0.095
    NSBezierPath(ovalIn: NSRect(x: ox + w * 0.365, y: oy + h * 0.555, width: eyeSize, height: eyeSize)).fill()
    NSBezierPath(ovalIn: NSRect(x: ox + w * 0.54, y: oy + h * 0.555, width: eyeSize, height: eyeSize)).fill()

    // 5 curled white tentacles
    NSColor.white.setStroke()
    let tentacleWidth = w * 0.088
    func drawTentacle(start: NSPoint, c1: NSPoint, c2: NSPoint, end: NSPoint) {
        let p = NSBezierPath()
        p.lineWidth = tentacleWidth
        p.lineCapStyle = .round
        p.move(to: start)
        p.curve(to: end, controlPoint1: c1, controlPoint2: c2)
        p.stroke()
    }

    drawTentacle(
        start: NSPoint(x: ox + w * 0.29, y: oy + h * 0.47),
        c1: NSPoint(x: ox + w * 0.21, y: oy + h * 0.33),
        c2: NSPoint(x: ox + w * 0.16, y: oy + h * 0.30),
        end: NSPoint(x: ox + w * 0.16, y: oy + h * 0.22)
    )
    drawTentacle(
        start: NSPoint(x: ox + w * 0.39, y: oy + h * 0.44),
        c1: NSPoint(x: ox + w * 0.36, y: oy + h * 0.28),
        c2: NSPoint(x: ox + w * 0.33, y: oy + h * 0.22),
        end: NSPoint(x: ox + w * 0.30, y: oy + h * 0.17)
    )
    drawTentacle(
        start: NSPoint(x: ox + w * 0.50, y: oy + h * 0.43),
        c1: NSPoint(x: ox + w * 0.50, y: oy + h * 0.29),
        c2: NSPoint(x: ox + w * 0.50, y: oy + h * 0.21),
        end: NSPoint(x: ox + w * 0.50, y: oy + h * 0.15)
    )
    drawTentacle(
        start: NSPoint(x: ox + w * 0.61, y: oy + h * 0.44),
        c1: NSPoint(x: ox + w * 0.64, y: oy + h * 0.28),
        c2: NSPoint(x: ox + w * 0.67, y: oy + h * 0.22),
        end: NSPoint(x: ox + w * 0.70, y: oy + h * 0.17)
    )
    drawTentacle(
        start: NSPoint(x: ox + w * 0.71, y: oy + h * 0.47),
        c1: NSPoint(x: ox + w * 0.79, y: oy + h * 0.33),
        c2: NSPoint(x: ox + w * 0.84, y: oy + h * 0.30),
        end: NSPoint(x: ox + w * 0.84, y: oy + h * 0.22)
    )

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
