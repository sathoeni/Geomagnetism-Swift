# Geomagnetism Swift
Swift class to calculate magnetic declination, magnetic field strength, inclination etc. for any point on the earth.

This fork embeds the **World Magnetic Model 2025 (WMM2025)** coefficients, released by NOAA/NGA/BGS on 2024-12-17 and valid through 2029-12-31. Validated against NOAA's official `WMM2025_TestValues.txt` across polar, mid-latitude, and equatorial points at multiple epochs; declination agrees within <0.01° (well inside the 0.1° WMM standard tolerance).

Upstream repository: [kanchudeep/Geomagnetism-Swift](https://github.com/kanchudeep/Geomagnetism-Swift).

## Installation (Swift Package Manager)

Add the package dependency to your `Package.swift`:

```swift
.package(url: "https://github.com/sathoeni/Geomagnetism-Swift.git", branch: "master"),
```

Or in Xcode: *File → Add Packages…* and enter the repo URL.

## Usage
```swift
import Geomagnetism

// Create instance with only location and without altitude & date
let gm = Geomagnetism(longitude: 123.45678, latitude: 76.54321)
print("Declination: \(gm.declination)")

// Create a date for calculation
let dateComponents = DateComponents(year: 2026, month: 7, day: 1)
let date = Calendar(identifier: .gregorian).date(from: dateComponents)!
// Update instance with altitude (in metres) and date apart from location
gm.calculate(longitude: 98.76543, latitude: 12.34567, altitude: 1234, date: date)
print("Declination: \(gm.declination)")
```

## Running tests

```
swift test
```

The test target cross-checks computed declination, inclination, and total intensity against the NOAA ground-truth values at multiple latitudes, longitudes, altitudes, and dates spanning the WMM2025 validity range.
