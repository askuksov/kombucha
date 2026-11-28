import AppKit
import KombuchaCore
import Testing
@testable import Kombucha

private func resting(_ level: Double) -> MenuBarIcon {
    MenuBarIcon(fill: level / 100, stopNotch: 0.8, glyph: nil, blocked: false)
}

/// Alpha of the drawn image at a point given in points from the top-left corner, rendered at 2x.
@MainActor
private func alpha(_ icon: MenuBarIcon, at point: NSPoint) throws -> CGFloat {
    let image = MenuBarIconImage.make(icon)
    let scale: CGFloat = 2
    let rep = try #require(NSBitmapImageRep(bitmapDataPlanes: nil,
                                            pixelsWide: Int(image.size.width * scale),
                                            pixelsHigh: Int(image.size.height * scale),
                                            bitsPerSample: 8,
                                            samplesPerPixel: 4,
                                            hasAlpha: true,
                                            isPlanar: false,
                                            colorSpaceName: .deviceRGB,
                                            bytesPerRow: 0,
                                            bitsPerPixel: 0))
    rep.size = image.size
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    image.draw(in: NSRect(origin: .zero, size: image.size))
    NSGraphicsContext.restoreGraphicsState()
    // Bitmap rows run from the top, like the point coordinates.
    return try #require(rep.colorAt(x: Int(point.x * scale), y: Int(point.y * scale))).alphaComponent
}

@MainActor
@Test(arguments: [
    MenuBarIcon(fill: 0.8, stopNotch: 0.8, glyph: nil, blocked: false),
    MenuBarIcon(fill: 0.45, stopNotch: 0.8, glyph: .bolt, blocked: false),
    MenuBarIcon(fill: 0.92, stopNotch: nil, glyph: .upArrow, blocked: false),
    MenuBarIcon(fill: 0.9, stopNotch: nil, glyph: .downArrow, blocked: false),
    MenuBarIcon(fill: 0.7, stopNotch: nil, glyph: .pause, blocked: false),
    MenuBarIcon(fill: 0.5, stopNotch: nil, glyph: nil, blocked: true),
])
func theImageIsATemplateOfTheMenuBarSize(icon: MenuBarIcon) {
    let image = MenuBarIconImage.make(icon)
    #expect(image.isTemplate)
    #expect(image.size == NSSize(width: 26, height: 16))
}

@MainActor
@Test func aFullBatteryIsFilledPastTheStopNotch() throws {
    #expect(try alpha(resting(100), at: NSPoint(x: 20, y: 8)) > 0.9)
    #expect(try alpha(resting(80), at: NSPoint(x: 20, y: 8)) < 0.1)
}

@MainActor
@Test func theNotchIsAGapInTheFill() throws {
    #expect(try alpha(resting(100), at: NSPoint(x: 17.64, y: 8)) < 0.1)
    #expect(try alpha(resting(100), at: NSPoint(x: 10, y: 8)) > 0.9)
}

@MainActor
@Test func anEmptyBatteryHasNoFill() throws {
    let empty = MenuBarIcon.make(snapshot: nil, supported: true)
    #expect(try alpha(empty, at: NSPoint(x: 6, y: 5)) < 0.1)
}
