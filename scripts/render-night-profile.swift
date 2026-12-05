import AppKit
import Foundation
let root = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let mode = CommandLine.arguments[2]
let width = 1200, height = mode == "hero" ? 280 : 90
let source = NSImage(contentsOfFile: "assets/night-\(mode).svg")!
let message = "> construyendo productos de punta a punta_"
let count = mode == "hero" ? 20 : message.count + 8
for frame in 0..<count {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    let context = NSGraphicsContext(bitmapImageRep: bitmap)!
    NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = context
    if mode == "hero" {
        source.draw(in: NSRect(x: 0, y: 0, width: width, height: height))
        if frame < 16 {
            let x = CGFloat(-180 + frame * 100)
            NSBezierPath(roundedRect: NSRect(x: 0, y: 0, width: width, height: height), xRadius: 34, yRadius: 34).addClip()
            NSGradient(colors: [.clear, NSColor.cyan.withAlphaComponent(0.08), .clear])!.draw(from: NSPoint(x: x - 150, y: 0), to: NSPoint(x: x + 150, y: 0), options: [])
        }
    } else {
        NSColor(calibratedRed: 8/255, green: 20/255, blue: 27/255, alpha: 1).setFill()
        NSBezierPath(roundedRect: NSRect(x: 0, y: 0, width: width, height: height), xRadius: 10, yRadius: 10).fill()
        let shown = String(message.prefix(min(frame + 1, message.count)))
        let style = NSMutableParagraphStyle(); style.alignment = .center
        let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.monospacedSystemFont(ofSize: 28, weight: .regular), .foregroundColor: NSColor(calibratedRed: 102/255, green: 239/255, blue: 240/255, alpha: 1), .paragraphStyle: style]
        (shown as NSString).draw(in: NSRect(x: 0, y: 29, width: width, height: 38), withAttributes: attrs)
    }
    NSGraphicsContext.restoreGraphicsState()
    try bitmap.representation(using: .png, properties: [:])!.write(to: root.appendingPathComponent(String(format: "%03d.png", frame)))
}
