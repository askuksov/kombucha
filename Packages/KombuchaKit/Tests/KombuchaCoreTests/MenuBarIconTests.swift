import KombuchaCore
import Testing

private func snapshot(level: Double,
                      onAC: Bool = true,
                      charging: Bool = false,
                      thresholds: Thresholds = .standard,
                      protection: Bool = true,
                      fullCharge: Bool = false,
                      writePath: WritePath = .ready,
                      heat: Bool = false,
                      discharging: Bool = false) -> ChargeSnapshot {
    ChargeSnapshot(level: level,
                   onAC: onAC,
                   charging: charging,
                   thresholds: thresholds,
                   protection: protection,
                   fullChargeActive: fullCharge,
                   writePath: writePath,
                   externalBatteryManager: nil,
                   heatHold: heat,
                   dischargeActive: discharging)
}

private func near(_ a: Double, _ b: Double) -> Bool { abs(a - b) < 1e-9 }

@Test func restingAtFullIsFilledWithTheNotch() {
    let icon = MenuBarIcon.make(snapshot: snapshot(level: 100), supported: true)
    #expect(icon == MenuBarIcon(fill: 1, stopNotch: 0.8, glyph: nil, blocked: false))
}

@Test func chargingHasTheBoltAndTheNotch() {
    let icon = MenuBarIcon.make(snapshot: snapshot(level: 45, charging: true), supported: true)
    #expect(near(icon.fill, 0.45))
    #expect(icon.stopNotch.map { near($0, 0.8) } == true)
    #expect(icon.glyph == .bolt)
    #expect(!icon.blocked)
}

@Test func fullChargeAndProtectionOffPointUp() {
    for item in [snapshot(level: 92, fullCharge: true), snapshot(level: 92, protection: false)] {
        let icon = MenuBarIcon.make(snapshot: item, supported: true)
        #expect(near(icon.fill, 0.92))
        #expect(icon.stopNotch == nil)
        #expect(icon.glyph == .upArrow)
        #expect(!icon.blocked)
    }
}

@Test func onBatteryHasNoMark() {
    let icon = MenuBarIcon.make(snapshot: snapshot(level: 60, onAC: false), supported: true)
    #expect(near(icon.fill, 0.6))
    #expect(icon.stopNotch == nil)
    #expect(icon.glyph == nil)
    #expect(!icon.blocked)
}

@Test func dischargingPointsDown() {
    let icon = MenuBarIcon.make(snapshot: snapshot(level: 90, discharging: true), supported: true)
    #expect(near(icon.fill, 0.9))
    #expect(icon.stopNotch == nil)
    #expect(icon.glyph == .downArrow)
    #expect(!icon.blocked)
}

@Test func heatPauseShowsPauseBars() {
    let icon = MenuBarIcon.make(snapshot: snapshot(level: 70, heat: true), supported: true)
    #expect(near(icon.fill, 0.7))
    #expect(icon.stopNotch == nil)
    #expect(icon.glyph == .pause)
}

@Test func aClosedGateIsBlocked() {
    let icon = MenuBarIcon.make(snapshot: snapshot(level: 50, writePath: .unreachable), supported: true)
    #expect(icon == MenuBarIcon(fill: 0.5, stopNotch: nil, glyph: nil, blocked: true))
}

@Test func aDischargeWithoutTheWritePathIsBlocked() {
    let icon = MenuBarIcon.make(snapshot: snapshot(level: 90, writePath: .unreachable, discharging: true), supported: true)
    #expect(icon.glyph == nil)
    #expect(icon.blocked)
}

@Test func noSnapshotIsAnEmptyBlockedBattery() {
    #expect(MenuBarIcon.make(snapshot: nil, supported: true) == MenuBarIcon(fill: 0, stopNotch: nil, glyph: nil, blocked: true))
}

@Test func anUnsupportedMacShowsTheLevelBlocked() {
    let icon = MenuBarIcon.make(snapshot: snapshot(level: 64), supported: false)
    #expect(near(icon.fill, 0.64))
    #expect(icon.stopNotch == nil)
    #expect(icon.glyph == nil)
    #expect(icon.blocked)
}

@Test func theNotchFollowsStop() {
    let icon = MenuBarIcon.make(snapshot: snapshot(level: 70, thresholds: .normalized(lower: 60, upper: 65)), supported: true)
    #expect(icon.stopNotch.map { near($0, 0.65) } == true)
}

@Test func theFillIsClampedAndNaNIsEmpty() {
    #expect(MenuBarIcon.make(snapshot: snapshot(level: 104), supported: true).fill == 1)
    #expect(MenuBarIcon.make(snapshot: snapshot(level: -3), supported: true).fill == 0)
    #expect(MenuBarIcon.make(snapshot: snapshot(level: .nan), supported: true).fill == 0)
}
