import KombuchaCore
import Testing

private func decode(minimum: Int?, maximum: Int?, average: Int?) -> BatteryLifetimeTemperature? {
    BatteryLifetimeTemperature.decode(minimum: minimum, maximum: maximum, average: average)
}

@Test func theDevMacDecodes() {
    #expect(decode(minimum: 7, maximum: 43, average: 248)
            == BatteryLifetimeTemperature(minimumCelsius: 7, maximumCelsius: 43, averageCelsius: 24.8))
}

@Test func aMissingCounterIsRejected() {
    #expect(decode(minimum: nil, maximum: 43, average: 248) == nil)
    #expect(decode(minimum: 7, maximum: nil, average: 248) == nil)
    #expect(decode(minimum: 7, maximum: 43, average: nil) == nil)
}

@Test func emptyCountersAreRejected() {
    #expect(decode(minimum: 0, maximum: 0, average: 0) == nil)
}

@Test func countersThatDisagreeAreRejected() {
    #expect(decode(minimum: 43, maximum: 7, average: 248) == nil)
    // An average in whole degrees.
    #expect(decode(minimum: 7, maximum: 43, average: 25) == nil)
    #expect(decode(minimum: 7, maximum: 43, average: 431) == nil)
    // Both ends are allowed.
    #expect(decode(minimum: 12, maximum: 43, average: 120) != nil)
    #expect(decode(minimum: 7, maximum: 43, average: 430) != nil)
}

@Test func anAverageBelowTenDegreesIsRejected() {
    // Whole degrees, or never filled, on a battery that has been near or below freezing: the range alone lets them in.
    #expect(decode(minimum: -5, maximum: 43, average: 25) == nil)
    #expect(decode(minimum: 0, maximum: 43, average: 25) == nil)
    #expect(decode(minimum: 0, maximum: 43, average: 0) == nil)
    #expect(decode(minimum: 7, maximum: 43, average: 99) == nil)
    #expect(decode(minimum: 7, maximum: 43, average: 100) != nil)
}

@Test func aNegativeMinimumIsKept() {
    #expect(decode(minimum: -5, maximum: 43, average: 248)?.minimumCelsius == -5)
}

@Test func aValueOutOfRangeIsRejected() {
    #expect(decode(minimum: -41, maximum: 43, average: 248) == nil)
    #expect(decode(minimum: 7, maximum: 101, average: 248) == nil)
    // −5 read as an unsigned 16-bit number.
    #expect(decode(minimum: 65531, maximum: 43, average: 248) == nil)
    #expect(decode(minimum: 7, maximum: 43, average: .max) == nil)
}
