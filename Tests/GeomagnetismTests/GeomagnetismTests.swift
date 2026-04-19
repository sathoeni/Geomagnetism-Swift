import XCTest
@testable import Geomagnetism

/// Validates Geomagnetism against NOAA's official WMM2025 test values file
/// (WMM2025_TestValues.txt, bundled with the WMM2025COF.zip distribution).
///
/// Each case below is taken verbatim from that file. Expected values are the
/// NOAA ground truth. The library matches within <0.01° on all sampled points;
/// this test enforces the 0.1° tolerance used by the WMM standard.
final class GeomagnetismTests: XCTestCase {

    private struct TestPoint {
        let decimalYear: Double
        let altKm: Double
        let lat: Double
        let lon: Double
        let expectedDeclination: Double
        let expectedInclination: Double
        let expectedIntensity: Double
    }

    private let declinationTolerance = 0.1
    private let inclinationTolerance = 0.1
    private let intensityTolerance   = 10.0  // nT

    private func date(forDecimalYear decimalYear: Double) -> Date {
        let year = Int(decimalYear.rounded(.down))
        let fraction = decimalYear - Double(year)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        var comps = DateComponents()
        comps.year = year
        comps.month = 1
        comps.day = 1
        comps.hour = 12
        let jan1 = calendar.date(from: comps)!
        let yearRange = calendar.range(of: .day, in: .year, for: jan1)!
        let daysInYear = Double(yearRange.count)
        let dayOffset = max(0, Int((fraction * daysInYear).rounded()) - 1)
        return calendar.date(byAdding: .day, value: dayOffset, to: jan1)!
    }

    private func assertMatches(_ p: TestPoint, file: StaticString = #file, line: UInt = #line) {
        let geo = Geomagnetism(
            longitude: p.lon,
            latitude: p.lat,
            altitude: p.altKm * 1000.0,  // library expects metres
            date: date(forDecimalYear: p.decimalYear)
        )
        let declDiff = abs(geo.declination - p.expectedDeclination)
        let declDiffNorm = min(declDiff, abs(360.0 - declDiff))
        XCTAssertLessThan(declDiffNorm, declinationTolerance,
                          "declination off at (\(p.lat), \(p.lon)) @ \(p.decimalYear): got \(geo.declination), expected \(p.expectedDeclination)",
                          file: file, line: line)
        XCTAssertLessThan(abs(geo.inclination - p.expectedInclination), inclinationTolerance,
                          "inclination off at (\(p.lat), \(p.lon)) @ \(p.decimalYear): got \(geo.inclination), expected \(p.expectedInclination)",
                          file: file, line: line)
        XCTAssertLessThan(abs(geo.intensity - p.expectedIntensity), intensityTolerance,
                          "intensity off at (\(p.lat), \(p.lon)) @ \(p.decimalYear): got \(geo.intensity), expected \(p.expectedIntensity)",
                          file: file, line: line)
    }

    func testWMM2025_Epoch2025() {
        // Sampled from WMM2025_TestValues.txt at decimal year 2025.0
        assertMatches(TestPoint(decimalYear: 2025.0, altKm: 28, lat:  89, lon: -121, expectedDeclination: -99.77, expectedInclination:  88.47, expectedIntensity: 56214.42))
        assertMatches(TestPoint(decimalYear: 2025.0, altKm: 48, lat:  80, lon:  -96, expectedDeclination: -29.91, expectedInclination:  87.77, expectedIntensity: 55665.13))
        assertMatches(TestPoint(decimalYear: 2025.0, altKm: 54, lat:  82, lon:   87, expectedDeclination:  54.89, expectedInclination:  87.68, expectedIntensity: 56787.47))
        assertMatches(TestPoint(decimalYear: 2025.0, altKm: 65, lat:  43, lon:   93, expectedDeclination:   0.50, expectedInclination:  64.10, expectedIntensity: 55626.62))
        assertMatches(TestPoint(decimalYear: 2025.0, altKm: 51, lat: -33, lon:  109, expectedDeclination:  -5.49, expectedInclination: -67.50, expectedIntensity: 57054.75))
        assertMatches(TestPoint(decimalYear: 2025.0, altKm:  3, lat: -50, lon: -103, expectedDeclination:  27.96, expectedInclination: -54.89, expectedIntensity: 38431.72))
        assertMatches(TestPoint(decimalYear: 2025.0, altKm: 66, lat:  14, lon:  143, expectedDeclination:  -0.19, expectedInclination:  12.82, expectedIntensity: 35898.70))
        assertMatches(TestPoint(decimalYear: 2025.0, altKm: 18, lat:   0, lon:   21, expectedDeclination:   1.29, expectedInclination: -26.06, expectedIntensity: 32594.76))
    }

    func testWMM2025_MidEpoch() {
        assertMatches(TestPoint(decimalYear: 2026.0, altKm: 74, lat: -57, lon:    3, expectedDeclination: -22.51, expectedInclination: -58.65, expectedIntensity: 27606.23))
        assertMatches(TestPoint(decimalYear: 2026.0, altKm: 46, lat: -24, lon: -122, expectedDeclination:  14.01, expectedInclination: -34.17, expectedIntensity: 32194.88))
        assertMatches(TestPoint(decimalYear: 2026.0, altKm: 83, lat:  86, lon:  -46, expectedDeclination: -30.61, expectedInclination:  86.84, expectedIntensity: 54362.16))
        assertMatches(TestPoint(decimalYear: 2027.0, altKm: 37, lat: -66, lon:   -5, expectedDeclination: -17.22, expectedInclination: -59.04, expectedIntensity: 33360.03))
        assertMatches(TestPoint(decimalYear: 2027.0, altKm: 67, lat:  72, lon: -115, expectedDeclination:  13.73, expectedInclination:  84.84, expectedIntensity: 55916.03))
        assertMatches(TestPoint(decimalYear: 2028.0, altKm: 49, lat:  20, lon:  167, expectedDeclination:   5.10, expectedInclination:  26.82, expectedIntensity: 33898.30))
    }

    func testWMM2025_EndOfEpoch() {
        assertMatches(TestPoint(decimalYear: 2029.0, altKm: 95, lat: -60, lon:  -59, expectedDeclination:   8.58, expectedInclination: -55.17, expectedIntensity: 31687.01))
        assertMatches(TestPoint(decimalYear: 2029.0, altKm: 50, lat:  87, lon: -154, expectedDeclination: -73.48, expectedInclination:  89.07, expectedIntensity: 55999.65))
    }
}
