// Run with `swift Icon.swift` to rebuild AppIcon.icns next to this source.
import Foundation
import CoreGraphics
import ImageIO

let rgb = CGColorSpace(name: CGColorSpace.sRGB)!
func color(_ hex: Int, alpha: CGFloat = 1) -> CGColor {
    let channels = [16, 8, 0].map { CGFloat((hex >> $0) & 255) / 255 }
    return CGColor(colorSpace: rgb, components: channels + [alpha])!
}

func draw(_ size: Int) -> CGImage {
    let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                      bytesPerRow: 0, space: rgb,
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let scale = CGFloat(size) / 1024
    c.scaleBy(x: scale, y: scale)
    c.translateBy(x: 512, y: 512)

    let tile = CGMutablePath()
    tile.move(to: CGPoint(x: 0, y: 412))
    for i in 0..<4 {
        let t = CGAffineTransform(rotationAngle: -.pi / 2 * CGFloat(i))
        tile.addLine(to: CGPoint(x: 150, y: 412), transform: t)
        tile.addCurve(to: CGPoint(x: 412, y: 150), control1: CGPoint(x: 355, y: 412),
                      control2: CGPoint(x: 412, y: 355), transform: t)
    }
    tile.closeSubpath()
    c.saveGState()
    c.setShadow(offset: CGSize(width: 0, height: -15 * scale), blur: 24 * scale,
                color: color(0x00162D, alpha: 0.30))
    c.addPath(tile)
    c.setFillColor(color(0x08244F))
    c.fillPath()
    c.restoreGState()

    c.addPath(tile)
    c.clip()
    let gradient = CGGradient(colorsSpace: rgb,
                              colors: [color(0x244E91), color(0x122E62), color(0x081B3D)] as CFArray,
                              locations: [0, 0.51, 1])!
    c.drawLinearGradient(gradient, start: CGPoint(x: -235, y: 412),
                         end: CGPoint(x: 235, y: -412), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    c.addPath(tile)
    c.setStrokeColor(color(0xFFFFFF, alpha: 0.16))
    c.setLineWidth(6)
    c.strokePath()

    func sector(_ start: CGFloat, _ end: CGFloat, _ hex: Int) {
        let gap: CGFloat = size <= 32 ? 6.5 : 3.8
        let a = (start + gap) * .pi / 180
        let b = (end - gap) * .pi / 180
        c.addArc(center: .zero, radius: 293, startAngle: a, endAngle: b, clockwise: false)
        c.addArc(center: .zero, radius: 214, startAngle: b, endAngle: a, clockwise: true)
        c.closePath()
        c.setLineWidth(14)
        c.setLineJoin(.round)
        c.setStrokeColor(color(hex))
        c.setFillColor(color(hex))
        c.drawPath(using: .fillStroke)
    }
    sector(90, 263, 0xFFFFFF)
    sector(263, 337, 0x8EC9FF)
    sector(337, 450, 0x40E2C0)
    c.setFillColor(color(0xFFFFFF))
    c.fillEllipse(in: CGRect(x: -48, y: -48, width: 96, height: 96))
    return c.makeImage()!
}

func buildIcon() throws {
    let fs = FileManager.default
    let folder = fs.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".iconset")
    try fs.createDirectory(at: folder, withIntermediateDirectories: false)
    defer { try? fs.removeItem(at: folder) }
    for points in [16, 32, 128, 256, 512] {
        for scale in [1, 2] {
            let suffix = scale == 2 ? "@2x" : ""
            let file = folder.appendingPathComponent("icon_\(points)x\(points)\(suffix).png")
            guard let png = CGImageDestinationCreateWithURL(file as CFURL, "public.png" as CFString, 1, nil)
            else { throw CocoaError(.fileWriteUnknown) }
            CGImageDestinationAddImage(png, draw(points * scale), nil)
            guard CGImageDestinationFinalize(png) else { throw CocoaError(.fileWriteUnknown) }
        }
    }
    let destination = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appendingPathComponent("AppIcon.icns")
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
    process.arguments = ["-c", "icns", folder.path, "-o", destination.path]
    try process.run()
    process.waitUntilExit()
    guard process.terminationStatus == 0 else { throw CocoaError(.fileWriteUnknown) }
}

do {
    try buildIcon()
} catch {
    fputs("Could not create AppIcon.icns: \(error)\n", stderr)
    exit(EXIT_FAILURE)
}
