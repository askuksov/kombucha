import Foundation

/// The day the battery was made, from `BatteryData` → `ManufactureDate`.
///
/// The format is undocumented: six ASCII digits packed big-endian, stored reversed, reading `YY MM DD` with
/// year = 1992 + YY. Any doubt gives nil rather than a wrong date.
public struct BatteryManufactureDate: Equatable, Sendable {
    public let year: Int
    public let month: Int
    public let day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    /// Nil unless `raw` is six ASCII digits that make a real Gregorian day no later than `today` in `timeZone`.
    public static func decode(_ raw: Int, today: Date, timeZone: TimeZone = .current) -> BatteryManufactureDate? {
        guard (0...0xFFFF_FFFF_FFFF).contains(raw) else { return nil }
        let bytes = (0..<6).map { UInt8(truncatingIfNeeded: raw >> (8 * (5 - $0))) }
        guard bytes.allSatisfy({ (0x30...0x39).contains($0) }) else { return nil }
        let digits = bytes.reversed().map { Int($0 - 0x30) }
        let candidate = BatteryManufactureDate(year: 1992 + digits[0] * 10 + digits[1],
                                               month: digits[2] * 10 + digits[3],
                                               day: digits[4] * 10 + digits[5])

        let calendar = gregorian(timeZone)
        // `Calendar` would roll Feb 30 over into March; a round trip that changes the day means it was not real.
        guard let made = calendar.date(from: candidate.components),
              calendar.dateComponents([.year, .month, .day], from: made) == candidate.components.dayOnly,
              calendar.startOfDay(for: made) <= calendar.startOfDay(for: today)
        else { return nil }
        return candidate
    }

    /// Noon of the day in `timeZone`, Gregorian.
    public func date(in timeZone: TimeZone = .current) -> Date {
        gregorian(timeZone).date(from: components)!
    }

    private var components: DateComponents {
        DateComponents(year: year, month: month, day: day, hour: 12)
    }
}

private extension DateComponents {
    var dayOnly: DateComponents { DateComponents(year: year, month: month, day: day) }
}

private func gregorian(_ timeZone: TimeZone) -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = timeZone
    return calendar
}
