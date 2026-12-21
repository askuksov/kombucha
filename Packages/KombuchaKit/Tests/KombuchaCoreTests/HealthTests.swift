import Foundation
import KombuchaCore
import Testing

private func values(cycleCount: Int? = 142,
                    designCapacity: Int? = 8579,
                    nominalChargeCapacity: Int? = 7964,
                    permanentFailureStatus: Int? = 0,
                    temperature: Int? = 3012,
                    voltage: Int? = 12634,
                    cellCount: Int? = 3,
                    manufactureDate: Int? = nil,
                    lifetimeMinimumTemperature: Int? = nil,
                    lifetimeMaximumTemperature: Int? = nil,
                    lifetimeAverageTemperature: Int? = nil) -> BatteryRegistryValues {
    BatteryRegistryValues(cycleCount: cycleCount,
                          designCapacity: designCapacity,
                          nominalChargeCapacity: nominalChargeCapacity,
                          permanentFailureStatus: permanentFailureStatus,
                          temperature: temperature,
                          voltage: voltage,
                          cellCount: cellCount,
                          manufactureDate: manufactureDate,
                          lifetimeMinimumTemperature: lifetimeMinimumTemperature,
                          lifetimeMaximumTemperature: lifetimeMaximumTemperature,
                          lifetimeAverageTemperature: lifetimeAverageTemperature)
}

@Test func aCompleteReadingIsDerived() throws {
    let health = try #require(BatteryHealth.derive(values()))
    #expect(health.cycleCount == 142)
    #expect(health.maximumCapacityPercent == 92)
    #expect(health.condition == .normal)
    #expect(health.temperatureCelsius == 30.12)
    #expect(health.voltageVolts == 12.634)
    #expect(health.fullChargeCapacityMAh == 7964)
    #expect(health.designCapacityMAh == 8579)
}

@Test func energyIsCapacityTimesCellsTimesNominalCellVoltage() throws {
    // 8579 mAh × 3 × 3.85 V = 99.09 Wh; 7964 mAh × 3 × 3.85 V = 91.98 Wh.
    let health = try #require(BatteryHealth.derive(values()))
    #expect(health.designEnergyWh == 99)
    #expect(health.fullChargeEnergyWh == 92)
}

@Test func withoutACellCountThereIsNoEnergy() throws {
    for cells in [nil, 0, -1] as [Int?] {
        let health = try #require(BatteryHealth.derive(values(cellCount: cells)))
        #expect(health.designEnergyWh == nil)
        #expect(health.fullChargeEnergyWh == nil)
    }
}

@Test(arguments: [(8579, 7964, 92), (8579, 8579, 100), (8579, 8578, 99), (100, 1, 1), (100, 0, 0)])
func theCapacityPercentFloors(designCapacity: Int, nominal: Int, expected: Int) throws {
    let health = try #require(BatteryHealth.derive(values(designCapacity: designCapacity, nominalChargeCapacity: nominal)))
    #expect(health.maximumCapacityPercent == expected)
}

@Test func aPermanentFailureRecommendsService() throws {
    let normal = try #require(BatteryHealth.derive(values(permanentFailureStatus: 0)))
    #expect(normal.condition == .normal)
    let failed = try #require(BatteryHealth.derive(values(permanentFailureStatus: 1)))
    #expect(failed.condition == .serviceRecommended)
}

@Test func theMarkIsBelowEighty() throws {
    let atEighty = try #require(BatteryHealth.derive(values(nominalChargeCapacity: 6864)))
    #expect(atEighty.maximumCapacityPercent == 80)
    #expect(!atEighty.needsService)
    let belowEighty = try #require(BatteryHealth.derive(values(nominalChargeCapacity: 6863)))
    #expect(belowEighty.maximumCapacityPercent == 79)
    #expect(belowEighty.needsService)
}

@Test func aPermanentFailureNeedsServiceAtAnyCapacity() throws {
    let failed = try #require(BatteryHealth.derive(values(nominalChargeCapacity: 8579, permanentFailureStatus: 1)))
    #expect(failed.maximumCapacityPercent == 100)
    #expect(failed.needsService)
}

@Test func aHealthyBatteryNeedsNoService() throws {
    let health = try #require(BatteryHealth.derive(values()))
    #expect(health.maximumCapacityPercent == 92)
    #expect(!health.needsService)
}

@Test func aMissingKeyGivesNoReading() {
    #expect(BatteryHealth.derive(values(cycleCount: nil)) == nil)
    #expect(BatteryHealth.derive(values(designCapacity: nil)) == nil)
    #expect(BatteryHealth.derive(values(nominalChargeCapacity: nil)) == nil)
    #expect(BatteryHealth.derive(values(permanentFailureStatus: nil)) == nil)
    #expect(BatteryHealth.derive(values(temperature: nil)) == nil)
    #expect(BatteryHealth.derive(values(voltage: nil)) == nil)
    #expect(BatteryHealth.derive(BatteryRegistryValues()) == nil)
}

@Test func aNegativeValueGivesNoReading() {
    #expect(BatteryHealth.derive(values(cycleCount: -1)) == nil)
    #expect(BatteryHealth.derive(values(designCapacity: -8579)) == nil)
    #expect(BatteryHealth.derive(values(nominalChargeCapacity: -1)) == nil)
    #expect(BatteryHealth.derive(values(permanentFailureStatus: -1)) == nil)
    #expect(BatteryHealth.derive(values(temperature: -1)) == nil)
    #expect(BatteryHealth.derive(values(voltage: -1)) == nil)
}

@Test func aZeroDesignCapacityGivesNoReadingRatherThanZeroPercent() {
    #expect(BatteryHealth.derive(values(designCapacity: 0)) == nil)
}

@Test func theUnitsAreScaled() throws {
    let health = try #require(BatteryHealth.derive(values(temperature: 0, voltage: 0)))
    #expect(health.temperatureCelsius == 0)
    #expect(health.voltageVolts == 0)
    let warm = try #require(BatteryHealth.derive(values(temperature: 4150, voltage: 8500)))
    #expect(warm.temperatureCelsius == 41.5)
    #expect(warm.voltageVolts == 8.5)
}

private let kyiv = TimeZone(identifier: "Europe/Kyiv")!
private let november28: Date = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = kyiv
    return calendar.date(from: DateComponents(year: 2026, month: 11, day: 28, hour: 12))!
}()

@Test func theManufactureDateIsDecoded() throws {
    let health = try #require(BatteryHealth.derive(values(manufactureDate: 52992131740467),
                                                   today: november28, timeZone: kyiv))
    #expect(health.manufactureDate == BatteryManufactureDate(year: 2025, month: 1, day: 20))
}

@Test func aBadManufactureDateLeavesTheRestOfTheHealth() throws {
    // Missing, not six digits, and 2026-11-29 (the day after "today").
    for raw in [nil, 0, 0x3932_3131_3433] as [Int?] {
        let health = try #require(BatteryHealth.derive(values(manufactureDate: raw), today: november28, timeZone: kyiv))
        #expect(health.manufactureDate == nil)
        #expect(health.cycleCount == 142)
    }
}

@Test func theLifetimeTemperatureIsDecoded() throws {
    let health = try #require(BatteryHealth.derive(values(lifetimeMinimumTemperature: 7,
                                                          lifetimeMaximumTemperature: 43,
                                                          lifetimeAverageTemperature: 248)))
    #expect(health.lifetimeTemperature
            == BatteryLifetimeTemperature(minimumCelsius: 7, maximumCelsius: 43, averageCelsius: 24.8))
}

@Test func badCountersLeaveTheRestOfTheHealth() throws {
    // Missing, and a minimum above the maximum.
    for (minimum, maximum, average) in [(nil, nil, nil), (43, 7, 248)] as [(Int?, Int?, Int?)] {
        let health = try #require(BatteryHealth.derive(values(lifetimeMinimumTemperature: minimum,
                                                              lifetimeMaximumTemperature: maximum,
                                                              lifetimeAverageTemperature: average)))
        #expect(health.lifetimeTemperature == nil)
        #expect(health.cycleCount == 142)
    }
}
