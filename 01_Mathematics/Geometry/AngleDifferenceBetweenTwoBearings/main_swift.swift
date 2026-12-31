// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data and output (the table of main_py.py). See ATTRIBUTION.md.
import Foundation

func angleDifference(a1: Double, a2: Double) -> Double {
  let diff = (a2 - a1).truncatingRemainder(dividingBy: 360)
  if diff < -180.0 {
    return 360.0 + diff
  } else if diff >= 180.0 {
    return -360.0 + diff
  } else {
    return diff
  }
}

func fmt(_ x: Double) -> String {
  let s = String(format: "%.11f", x)
  return String(repeating: " ", count: max(0, 19 - s.count)) + s
}

let testCases: [(Double, Double)] = [
  (20.0, 45.0),
  (-45, 45),
  (-85, 90),
  (-95, 90),
  (-45, 125),
  (-45, 145),
  (29.4803, -88.6381),
  (-78.3251, -159.036),
  (-70099.74233810938, 29840.67437876723),
  (-165313.6666297357, 33693.9894517456),
  (1174.8380510598456, -154146.66490124757),
  (60175.77306795546, 42213.07192354373)
]

print(".-------- b1 --------.-------- b2 --------.-------- db --------.")
for (b1, b2) in testCases {
  print("| \(fmt(b1))| \(fmt(b2))| \(fmt(angleDifference(a1: b1, a2: b2)))|")
}
