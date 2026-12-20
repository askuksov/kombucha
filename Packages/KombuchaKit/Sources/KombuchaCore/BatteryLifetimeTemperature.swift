/// The lowest, highest and average temperature the battery has recorded, from `BatteryData` → `LifetimeData`.
///
/// The fields are undocumented. The units were inferred from the values: the minimum and maximum read as whole
/// degrees Celsius, the average as tenths. Any doubt gives nil rather than a wrong number.
public struct BatteryLifetimeTemperature: Equatable, Sendable {
    public let minimumCelsius: Int
    public let maximumCelsius: Int
    public let averageCelsius: Double

    public init(minimumCelsius: Int, maximumCelsius: Int, averageCelsius: Double) {
        self.minimumCelsius = minimumCelsius
        self.maximumCelsius = maximumCelsius
        self.averageCelsius = averageCelsius
    }

    /// `average` is in tenths of a degree. Nil when a counter is missing or the three do not fit together.
    public static func decode(minimum: Int?, maximum: Int?, average: Int?) -> BatteryLifetimeTemperature? {
        let plausible = -40...100
        guard let minimum, let maximum, let average,
              plausible.contains(minimum), plausible.contains(maximum),
              // Equal ends are counters that were never filled.
              minimum < maximum,
              (minimum * 10...maximum * 10).contains(average),
              // Below 10 °C the average is more likely in whole degrees, or empty, than true.
              average >= 100
        else { return nil }
        return BatteryLifetimeTemperature(minimumCelsius: minimum,
                                          maximumCelsius: maximum,
                                          averageCelsius: Double(average) / 10)
    }
}
