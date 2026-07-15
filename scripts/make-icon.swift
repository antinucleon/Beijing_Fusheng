#!/usr/bin/env swift

import AppKit
import Foundation

guard CommandLine.arguments.count == 2 else {
    fputs("Usage: make-icon.swift <output.iconset>\n", stderr)
    exit(2)
}

let outputURL = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: outputURL, withIntermediateDirectories: true)

let variants: [(String, Int)] = [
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

func point(_ x: CGFloat, _ y: CGFloat, scale: CGFloat) -> NSPoint {
    NSPoint(x: x * scale, y: y * scale)
}

func renderIcon(size: Int) throws -> Data {
    guard let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: size,
        pixelsHigh: size,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else { throw CocoaError(.fileWriteUnknown) }

    let scale = CGFloat(size) / 1024
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    NSGraphicsContext.current?.imageInterpolation = .high

    NSColor.clear.setFill()
    NSRect(x: 0, y: 0, width: size, height: size).fill()

    let tileRect = NSRect(x: 72 * scale, y: 72 * scale, width: 880 * scale, height: 880 * scale)
    let tile = NSBezierPath(roundedRect: tileRect, xRadius: 210 * scale, yRadius: 210 * scale)
    let gradient = NSGradient(colorsAndLocations:
        (NSColor(red: 0.055, green: 0.105, blue: 0.125, alpha: 1), 0),
        (NSColor(red: 0.012, green: 0.028, blue: 0.040, alpha: 1), 1)
    )!
    gradient.draw(in: tile, angle: -58)

    NSGraphicsContext.saveGraphicsState()
    tile.addClip()
    NSColor(red: 0.14, green: 0.90, blue: 0.72, alpha: 0.14).setStroke()
    for offset in stride(from: -260, through: 1260, by: 105) {
        let grid = NSBezierPath()
        grid.move(to: point(CGFloat(offset), 0, scale: scale))
        grid.line(to: point(CGFloat(offset) + 350, 1024, scale: scale))
        grid.lineWidth = max(1, 2 * scale)
        grid.stroke()
    }

    let route = NSBezierPath()
    route.move(to: point(164, 355, scale: scale))
    route.curve(to: point(390, 615, scale: scale), controlPoint1: point(245, 360, scale: scale), controlPoint2: point(280, 610, scale: scale))
    route.curve(to: point(846, 692, scale: scale), controlPoint1: point(560, 620, scale: scale), controlPoint2: point(680, 785, scale: scale))
    route.lineCapStyle = .round
    route.lineJoinStyle = .round
    route.lineWidth = 36 * scale
    NSColor(red: 0.15, green: 0.90, blue: 0.72, alpha: 0.92).setStroke()
    route.stroke()

    for (x, y) in [(165, 355), (390, 615), (620, 680), (846, 692)] {
        let nodeRect = NSRect(x: (CGFloat(x) - 27) * scale, y: (CGFloat(y) - 27) * scale, width: 54 * scale, height: 54 * scale)
        NSColor(red: 0.02, green: 0.08, blue: 0.09, alpha: 1).setFill()
        NSBezierPath(ovalIn: nodeRect).fill()
        NSColor.white.withAlphaComponent(0.92).setStroke()
        let node = NSBezierPath(ovalIn: nodeRect.insetBy(dx: 8 * scale, dy: 8 * scale))
        node.lineWidth = 7 * scale
        node.stroke()
    }
    NSGraphicsContext.restoreGraphicsState()

    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = .center
    let attributes: [NSAttributedString.Key: Any] = [
        .font: NSFont(name: "PingFangSC-Semibold", size: 430 * scale) ?? NSFont.systemFont(ofSize: 430 * scale, weight: .bold),
        .foregroundColor: NSColor.white,
        .paragraphStyle: paragraph,
        .shadow: {
            let shadow = NSShadow()
            shadow.shadowColor = NSColor.black.withAlphaComponent(0.38)
            shadow.shadowBlurRadius = 34 * scale
            shadow.shadowOffset = NSSize(width: 0, height: -12 * scale)
            return shadow
        }()
    ]
    let textRect = NSRect(x: 160 * scale, y: 225 * scale, width: 704 * scale, height: 540 * scale)
    NSString(string: "京").draw(in: textRect, withAttributes: attributes)

    NSColor.white.withAlphaComponent(0.10).setStroke()
    tile.lineWidth = max(1, 4 * scale)
    tile.stroke()

    NSGraphicsContext.restoreGraphicsState()
    guard let png = bitmap.representation(using: .png, properties: [:]) else {
        throw CocoaError(.fileWriteUnknown)
    }
    return png
}

for (name, size) in variants {
    try renderIcon(size: size).write(to: outputURL.appendingPathComponent(name))
}
