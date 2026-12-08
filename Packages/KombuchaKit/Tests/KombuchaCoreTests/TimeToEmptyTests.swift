import Testing
@testable import KombuchaCore

@Test func onACThereIsNoTimeToEmpty() {
    #expect(TimeToEmpty.derive(onBattery: false, minutes: 877) == nil)
    #expect(TimeToEmpty.derive(onBattery: false, minutes: 0) == nil)
}

@Test func onBatteryAPositiveValueIsTheEstimate() {
    #expect(TimeToEmpty.derive(onBattery: true, minutes: 877) == .minutes(877))
    #expect(TimeToEmpty.derive(onBattery: true, minutes: 1) == .minutes(1))
}

@Test func onBatteryNoPositiveValueMeansCalculating() {
    #expect(TimeToEmpty.derive(onBattery: true, minutes: -1) == .calculating)
    #expect(TimeToEmpty.derive(onBattery: true, minutes: 0) == .calculating)
    #expect(TimeToEmpty.derive(onBattery: true, minutes: nil) == .calculating)
}
