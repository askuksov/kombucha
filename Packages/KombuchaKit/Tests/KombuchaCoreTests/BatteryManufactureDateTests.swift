import Foundation
import KombuchaCore
import Testing

private let kyiv = TimeZone(identifier: "Europe/Kyiv")!

private func kyivDate(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12, minute: Int = 0) -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = kyiv
    return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
}

private let today = kyivDate(2026, 11, 28)

/// The registry integer for a `YYMMDD` string: the registry stores the digits reversed, as ASCII, big-endian.
private func raw(_ yymmdd: String) -> Int {
    String(yymmdd.reversed()).utf8.reduce(0) { $0 << 8 | Int($1) }
}

private func decode(_ value: Int, today: Date = today) -> BatteryManufactureDate? {
    BatteryManufactureDate.decode(value, today: today, timeZone: kyiv)
}

@Test func theDevMacsDecode() {
    #expect(decode(52992131740467) == BatteryManufactureDate(year: 2025, month: 1, day: 20))   // M4 Pro
    #expect(decode(54091777585203) == BatteryManufactureDate(year: 2022, month: 9, day: 21))   // M1 Pro
    #expect(decode(54091727255090) == BatteryManufactureDate(year: 2018, month: 6, day: 21))   // 2018 forum sample
    #expect(raw("330120") == 52992131740467)
}

@Test func aValueThatIsNotSixDigitsIsRejected() {
    for value in [0, -1, 0x1_0000_0000_0000, 5_299_213_174_046, 0x4142_3130_3333] {
        #expect(decode(value) == nil, "accepted \(value)")
    }
}

@Test func anImpossibleDayIsRejected() {
    for yymmdd in ["331320", "330230", "330100", "330001"] {
        #expect(decode(raw(yymmdd)) == nil, "accepted \(yymmdd)")
    }
}

@Test func aDayAfterTodayIsRejected() {
    #expect(decode(raw("341129")) == nil)
    #expect(decode(raw("341128")) == BatteryManufactureDate(year: 2026, month: 11, day: 28))
    #expect(decode(raw("341128"), today: kyivDate(2026, 11, 28, hour: 0, minute: 30)) != nil)
    #expect(decode(raw("341129"), today: kyivDate(2026, 11, 28, hour: 23, minute: 59)) == nil)
}

@Test func theDayIsNoonInTheGivenZone() {
    #expect(BatteryManufactureDate(year: 2025, month: 1, day: 20).date(in: kyiv) == kyivDate(2025, 1, 20))
}
