import Foundation
import Testing
@testable import Kombucha

@Test func theUnitFollowsTheLocale() {
    #expect(TemperatureUnit(locale: Locale(identifier: "en_US")) == .fahrenheit)
    // The region decides over the language, and an explicit Celsius choice wins over a Fahrenheit region.
    for identifier in ["en_US@rg=uazzzz", "de_DE", "uk_UA", "en_US@mu=celsius"] {
        #expect(TemperatureUnit(locale: Locale(identifier: identifier)) == .celsius, "\(identifier)")
    }
}

@Test func fahrenheitConverts() {
    #expect(abs(TemperatureUnit.fahrenheit.degrees(30.13) - 86.234) < 0.001)
    #expect(TemperatureUnit.celsius.degrees(30.13) == 30.13)
    #expect([31, 37, 40, -5, -40].map(TemperatureUnit.fahrenheit.wholeDegrees) == [88, 99, 104, 23, -40])
    #expect(TemperatureUnit.celsius.wholeDegrees(31) == 31)
}
