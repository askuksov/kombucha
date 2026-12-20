import KombuchaCore
import Testing
@testable import Kombucha

@Test func theRegistryKeysGiveTheHealthSystemSettingsShows() {
    // F-HLT-1, with the two keys that are not health left in.
    let properties: [String: Any] = ["CycleCount": 297, "DesignCapacity": 8579, "NominalChargeCapacity": 7964,
                                     "AppleRawMaxCapacity": 7720, "MaxCapacity": 100,
                                     "PermanentFailureStatus": 0, "Temperature": 3013, "Voltage": 12651]
    let health = BatteryHealth.derive(BatteryHealthReader.values(from: properties))
    #expect(health?.maximumCapacityPercent == 92)
    #expect(health?.cycleCount == 297)
    #expect(health?.condition == .normal)
}

@Test func theCellsAreCountedFromCellVoltage() {
    #expect(BatteryHealthReader.cellCount(from: ["BatteryData": ["CellVoltage": [4051, 4049, 4050]]]) == 3)
}

@Test func aMissingOrEmptyCellVoltageGivesNoCellCount() {
    #expect(BatteryHealthReader.cellCount(from: [:]) == nil)
    #expect(BatteryHealthReader.cellCount(from: ["BatteryData": [String: Any]()]) == nil)
    #expect(BatteryHealthReader.cellCount(from: ["BatteryData": ["CellVoltage": [Int]()]]) == nil)
    #expect(BatteryHealthReader.cellCount(from: ["BatteryData": ["CellVoltage": 4051]]) == nil)
}

@Test func aValueOfAnotherTypeCountsAsMissing() {
    let values = BatteryHealthReader.values(from: ["CycleCount": "297", "DesignCapacity": 8579])
    #expect(values.cycleCount == nil)
    #expect(values.designCapacity == 8579)
}

@Test func theTemperatureIsHundredthsOfADegree() {
    #expect(BatteryHealthReader.temperatureCelsius(from: ["Temperature": 3062]) == 30.62)
}

@Test func aMissingOrUselessTemperatureIsNil() {
    #expect(BatteryHealthReader.temperatureCelsius(from: [:]) == nil)
    #expect(BatteryHealthReader.temperatureCelsius(from: ["Temperature": 0]) == nil)
    #expect(BatteryHealthReader.temperatureCelsius(from: ["Temperature": "hot"]) == nil)
}

@Test func aConnectedAdapterHasWatts() {
    #expect(BatteryHealthReader.adapterPresent(from: ["AdapterDetails": ["Watts": 140, "FamilyCode": 1]]) == true)
}

@Test func aPulledCableLeavesOnlyTheFamilyCode() {
    #expect(BatteryHealthReader.adapterPresent(from: ["AdapterDetails": ["FamilyCode": 0]]) == false)
    #expect(BatteryHealthReader.adapterPresent(from: ["AdapterDetails": ["Watts": 0]]) == false)
}

@Test func withoutAdapterDetailsTheCableIsUnknown() {
    #expect(BatteryHealthReader.adapterPresent(from: [:]) == nil)
    #expect(BatteryHealthReader.adapterPresent(from: ["AdapterDetails": "140 W"]) == nil)
}

@Test func theManufactureDateIsReadFromBatteryData() {
    #expect(BatteryHealthReader.manufactureDate(from: ["BatteryData": ["ManufactureDate": 52992131740467]]) == 52992131740467)
    #expect(BatteryHealthReader.manufactureDate(from: [:]) == nil)
    // The top-level key is gone since Big Sur and held another format; it is not the source.
    #expect(BatteryHealthReader.manufactureDate(from: ["ManufactureDate": 52992131740467]) == nil)
    #expect(BatteryHealthReader.manufactureDate(from: ["BatteryData": ["ManufactureDate": "021033"]]) == nil)
    #expect(BatteryHealthReader.values(from: ["BatteryData": ["ManufactureDate": 52992131740467]]).manufactureDate
            == 52992131740467)
}

@Test func theLifetimeCountersAreReadFromLifetimeData() {
    let counters: [String: Any] = ["MinimumTemperature": 7, "MaximumTemperature": 43, "AverageTemperature": 248]
    let read = BatteryHealthReader.values(from: ["BatteryData": ["LifetimeData": counters]])
    #expect(read.lifetimeMinimumTemperature == 7)
    #expect(read.lifetimeMaximumTemperature == 43)
    #expect(read.lifetimeAverageTemperature == 248)
    #expect(BatteryHealthReader.values(from: ["BatteryData": counters]).lifetimeMinimumTemperature == nil)
    #expect(BatteryHealthReader.values(from: [:]).lifetimeAverageTemperature == nil)
}
