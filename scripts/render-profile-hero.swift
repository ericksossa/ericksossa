import AppKit
import Foundation

// Render the checked-in SVG with one soft sweep. Run from the repository root:
// mkdir -p /tmp/profile-hero-frames && swift -module-cache-path /tmp/profile-hero-swift-cache scripts/render-profile-hero.swift /tmp/profile-hero-frames
// ffmpeg -framerate 12 -i /tmp/profile-hero-frames/%03d.png -filter_complex '[0:v]fps=8,scale=800:-2:flags=lanczos,split[a][b];[a]palettegen=max_colors=64:stats_mode=diff[p];[b][p]paletteuse=dither=none:diff_mode=rectangle' -loop -1 -y assets/profile-hero.gif
let output = CommandLine.arguments[1]
let width = 1200, height = 310
let url = URL(fileURLWithPath: "assets/profile-hero-v3.svg")
guard let original = NSImage(contentsOf: url) else { fatalError("Cannot load SVG") }
for frame in 0..<30 {
    guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0), let context = NSGraphicsContext(bitmapImageRep: bitmap) else { fatalError("Cannot create frame") }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = context
    original.draw(in: NSRect(x: 0, y: 0, width: width, height: height), from: .zero, operation: .copy, fraction: 1)
    // The light enters and exits the frame; the last frames are identical to the original.
    if frame > 0 && frame < 25 {
        let progress = CGFloat(frame - 1) / 23
        let x = -250 + progress * 1700
        let colors = [NSColor.white.withAlphaComponent(0), NSColor.white.withAlphaComponent(0.065), NSColor.white.withAlphaComponent(0)]
        let gradient = NSGradient(colors: colors)!
        NSBezierPath(roundedRect: NSRect(x: 0, y: 0, width: width, height: height), xRadius: 51, yRadius: 51).addClip()
        gradient.draw(from: NSPoint(x: x - 180, y: 0), to: NSPoint(x: x + 180, y: 0), options: [])
    }
    NSGraphicsContext.restoreGraphicsState()
    guard let data = bitmap.representation(using: .png, properties: [:]) else { fatalError("Cannot encode frame") }
    try data.write(to: URL(fileURLWithPath: output).appendingPathComponent(String(format: "%03d.png", frame)))
}
