/// What the menu bar battery shows: the fill is the charge level, the mark inside tells the state.
public struct MenuBarIcon: Equatable, Sendable {
    public enum Glyph: Equatable, Sendable { case bolt, upArrow, downArrow, pause }

    /// Share of the body that is filled, 0...1.
    public let fill: Double
    /// Where the Stop notch sits, 0...1; only while protection holds or charges toward Stop.
    public let stopNotch: Double?
    public let glyph: Glyph?
    /// Kombucha cannot manage: the fill is dimmed and a slash crosses the icon.
    public let blocked: Bool

    public init(fill: Double, stopNotch: Double?, glyph: Glyph?, blocked: Bool) {
        self.fill = fill
        self.stopNotch = stopNotch
        self.glyph = glyph
        self.blocked = blocked
    }

    public static func make(snapshot: ChargeSnapshot?, supported: Bool) -> MenuBarIcon {
        let symbol = MenuBarSymbol.symbol(snapshot: snapshot, supported: supported)
        let level = snapshot?.level ?? 0
        // Written so that a NaN level reads as empty.
        let fill = level.isFinite ? min(max(level / 100, 0), 1) : 0
        let stop = snapshot.map { Double($0.thresholds.upper) / 100 }
        switch symbol {
        case .resting: return MenuBarIcon(fill: fill, stopNotch: stop, glyph: nil, blocked: false)
        case .charging: return MenuBarIcon(fill: fill, stopNotch: stop, glyph: .bolt, blocked: false)
        case .fullCharge: return MenuBarIcon(fill: fill, stopNotch: nil, glyph: .upArrow, blocked: false)
        case .onBattery: return MenuBarIcon(fill: fill, stopNotch: nil, glyph: nil, blocked: false)
        case .discharging: return MenuBarIcon(fill: fill, stopNotch: nil, glyph: .downArrow, blocked: false)
        case .heatPaused: return MenuBarIcon(fill: fill, stopNotch: nil, glyph: .pause, blocked: false)
        case .blocked: return MenuBarIcon(fill: fill, stopNotch: nil, glyph: nil, blocked: true)
        }
    }
}
