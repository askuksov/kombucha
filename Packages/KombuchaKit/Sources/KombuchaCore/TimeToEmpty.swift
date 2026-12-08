/// macOS's own estimate of the time until the battery is empty, as IOPowerSources gives it (FR-PNL-7).
public enum TimeToEmpty: Equatable, Sendable {
    /// On battery, but macOS has no estimate yet.
    case calculating
    case minutes(Int)

    /// Nil on AC. On battery, a positive "Time to Empty" is the estimate; -1 (macOS still calculating), 0 or a
    /// missing value reads as calculating.
    public static func derive(onBattery: Bool, minutes: Int?) -> TimeToEmpty? {
        guard onBattery else { return nil }
        guard let minutes, minutes > 0 else { return .calculating }
        return .minutes(minutes)
    }
}
