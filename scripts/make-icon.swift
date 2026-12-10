// Draws the app icon into an .iconset folder. Usage: swift make-icon.swift <out.iconset>
import AppKit

let output = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

func render(_ pixels: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = CGFloat(pixels)

    let tile = NSRect(x: s * 0.1, y: s * 0.1, width: s * 0.8, height: s * 0.8)
    NSColor(white: 0.96, alpha: 1).setFill()
    NSBezierPath(roundedRect: tile, xRadius: s * 0.18, yRadius: s * 0.18).fill()

    NSColor(red: 1.0, green: 0.37, blue: 0.34, alpha: 1).setFill()
    NSBezierPath(ovalIn: NSRect(x: s * 0.24, y: s * 0.24, width: s * 0.52, height: s * 0.52)).fill()

    let cross = NSBezierPath()
    cross.lineWidth = s * 0.06
    cross.lineCapStyle = .round
    cross.move(to: NSPoint(x: s * 0.39, y: s * 0.39))
    cross.line(to: NSPoint(x: s * 0.61, y: s * 0.61))
    cross.move(to: NSPoint(x: s * 0.39, y: s * 0.61))
    cross.line(to: NSPoint(x: s * 0.61, y: s * 0.39))
    NSColor(red: 0.36, green: 0.0, blue: 0.0, alpha: 1).setStroke()
    cross.stroke()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

for size in [16, 32, 128, 256, 512] {
    try render(size).write(to: output.appendingPathComponent("icon_\(size)x\(size).png"))
    try render(size * 2).write(to: output.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}
