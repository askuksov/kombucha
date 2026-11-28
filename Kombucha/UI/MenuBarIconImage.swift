import AppKit
import KombuchaCore

/// Draws the menu bar battery as a template image: outline, a fill as wide as the level, and the state mark.
enum MenuBarIconImage {
    static let size = NSSize(width: 26, height: 16)

    private static let body = NSRect(x: 1, y: 2.5, width: 22, height: 11)
    private static let cap = NSRect(x: 23.6, y: 6, width: 1.6, height: 4)
    private static let inner = NSRect(x: 2.6, y: 4.1, width: 18.8, height: 7.8)
    private static let centre = NSPoint(x: 12, y: 8)
    private static let dimmed: CGFloat = 0.45
    /// Width of the cleared halo around a glyph, so it reads over the fill.
    private static let halo: CGFloat = 1.1

    static func make(_ icon: MenuBarIcon) -> NSImage {
        let image = NSImage(size: size, flipped: true) { _ in
            draw(icon)
            return true
        }
        image.isTemplate = true
        return image
    }

    private static func draw(_ icon: MenuBarIcon) {
        let ink = NSColor.black
        let strength: CGFloat = icon.blocked ? dimmed : 1

        let outline = NSBezierPath(roundedRect: body, xRadius: 3, yRadius: 3)
        outline.lineWidth = 1
        ink.withAlphaComponent(strength).setStroke()
        outline.stroke()

        ink.withAlphaComponent(dimmed).setFill()
        NSBezierPath(roundedRect: cap, xRadius: 0.8, yRadius: 0.8).fill()

        let width = inner.width * icon.fill
        if width > 0 {
            ink.withAlphaComponent(strength).setFill()
            NSBezierPath(roundedRect: NSRect(x: inner.minX, y: inner.minY, width: width, height: inner.height),
                         xRadius: 1.4, yRadius: 1.4).fill()
        }

        if let stop = icon.stopNotch {
            let x = inner.minX + inner.width * stop
            clear(NSBezierPath(rect: NSRect(x: x - 0.6, y: inner.minY, width: 1.2, height: inner.height)), filled: true)
            ink.setFill()
            NSBezierPath(rect: NSRect(x: x - 0.5, y: body.minY - 2, width: 1, height: 2.2)).fill()
            NSBezierPath(rect: NSRect(x: x - 0.5, y: body.maxY - 0.2, width: 1, height: 2.2)).fill()
        }

        if let glyph = icon.glyph {
            for path in paths(glyph) {
                path.lineWidth = halo
                path.lineJoinStyle = .round
                clear(path, filled: false)
                ink.setFill()
                path.fill()
            }
        }

        if icon.blocked {
            let slash = NSBezierPath()
            slash.move(to: NSPoint(x: 3, y: 15))
            slash.line(to: NSPoint(x: 23, y: 1))
            slash.lineCapStyle = .round
            slash.lineWidth = 3
            clear(slash, filled: false)
            slash.lineWidth = 1.2
            ink.setStroke()
            slash.stroke()
        }
    }

    /// Erases what lies under the path: its stroke, or its fill.
    private static func clear(_ path: NSBezierPath, filled: Bool) {
        guard let context = NSGraphicsContext.current else { return }
        context.saveGraphicsState()
        context.compositingOperation = .clear
        if filled { path.fill() } else { path.stroke() }
        context.restoreGraphicsState()
    }

    private static func paths(_ glyph: MenuBarIcon.Glyph) -> [NSBezierPath] {
        switch glyph {
        case .bolt:
            return [polygon([(0.15, -1), (-0.55, 0.12), (-0.05, 0.12), (-0.2, 1), (0.55, -0.15), (0.05, -0.15)], scale: 5.2)]
        case .upArrow:
            return [polygon(arrow(direction: -1), scale: 4.6)]
        case .downArrow:
            return [polygon(arrow(direction: 1), scale: 4.6)]
        case .pause:
            let scale: CGFloat = 4.2
            return [-0.35, 0.35].map { dx in
                NSBezierPath(roundedRect: NSRect(x: centre.x + (dx - 0.22) * scale, y: centre.y - 0.8 * scale,
                                                 width: 0.44 * scale, height: 1.6 * scale),
                             xRadius: 0.4, yRadius: 0.4)
            }
        }
    }

    /// Unit arrow pointing up (direction -1) or down (direction 1) in flipped coordinates.
    private static func arrow(direction k: CGFloat) -> [(CGFloat, CGFloat)] {
        [(0, k), (0.7, k * 0.05), (0.25, k * 0.05), (0.25, -k), (-0.25, -k), (-0.25, k * 0.05), (-0.7, k * 0.05)]
    }

    private static func polygon(_ points: [(CGFloat, CGFloat)], scale: CGFloat) -> NSBezierPath {
        let path = NSBezierPath()
        for (index, point) in points.enumerated() {
            let p = NSPoint(x: centre.x + point.0 * scale, y: centre.y + point.1 * scale)
            if index == 0 { path.move(to: p) } else { path.line(to: p) }
        }
        path.close()
        return path
    }
}
