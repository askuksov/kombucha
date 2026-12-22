import Foundation

/// The unit macOS shows temperatures in: the region, overridden by Language & Region → Temperature.
/// Kombucha keeps every reading in °C and converts only for display.
enum TemperatureUnit: Equatable, Sendable {
    case celsius, fahrenheit

    init(locale: Locale) {
        self = UnitTemperature(forLocale: locale, usage: .weather) == .fahrenheit ? .fahrenheit : .celsius
    }

    /// Only `Locale.current` carries the Temperature setting; a locale rebuilt from its identifier loses it.
    static var current: TemperatureUnit { TemperatureUnit(locale: .current) }

    func degrees(_ celsius: Double) -> Double {
        switch self {
        case .celsius: celsius
        case .fahrenheit: celsius * 9 / 5 + 32
        }
    }

    func wholeDegrees(_ celsius: Int) -> Int {
        Int(degrees(Double(celsius)).rounded())
    }
}
