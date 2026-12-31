// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py's table: the task's twelfth angle 399, normalization keeps the sign, each value rounded to 4 decimals and padded to 16 columns). See ATTRIBUTION.md.
import Foundation

func normalize(_ f: Double, N: Double) -> Double {
  var a = f

  while a <= -N { a += N }
  while a >= N { a -= N }

  return a
}

func normalizeToDeg(_ f: Double) -> Double {
  return normalize(f, N: 360)
}

func normalizeToGrad(_ f: Double) -> Double {
  return normalize(f, N: 400)
}

func normalizeToMil(_ f: Double) -> Double {
  return normalize(f, N: 6400)
}

func normalizeToRad(_ f: Double) -> Double {
  return normalize(f, N: 2 * .pi)
}

func d2g(_ f: Double) -> Double { f * 10 / 9 }
func d2m(_ f: Double) -> Double { f * 160 / 9 }
func d2r(_ f: Double) -> Double { f * .pi / 180 }

func g2d(_ f: Double) -> Double { f * 9 / 10 }
func g2m(_ f: Double) -> Double { f * 16 }
func g2r(_ f: Double) -> Double { f * .pi / 200 }

func m2d(_ f: Double) -> Double { f * 9 / 160 }
func m2g(_ f: Double) -> Double { f / 16 }
func m2r(_ f: Double) -> Double { f * .pi / 3200 }

func r2d(_ f: Double) -> Double { f * 180 / .pi }
func r2g(_ f: Double) -> Double { f * 200 / .pi }
func r2m(_ f: Double) -> Double { f * 3200 / .pi }

// Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
// double, its exact error e comes from Dekker's two-product (no fma needed).
func fmt(_ x: Double) -> String {
  let a = abs(x)
  let p = a * 10000.0
  let c = 134217729.0 * a
  let ah = c - (c - a)
  let al = a - ah
  let e = (ah * 10000.0 - p) + al * 10000.0
  let r = p.rounded(.down)
  let t = (p - r) - 0.5
  var n = Int(r)
  if t > 0 || (t == 0 && e > 0) {
    n += 1
  } else if t == 0 && e == 0 && n % 2 == 1 {
    n += 1
  }
  var frac = String(10000 + n % 10000).dropFirst()
  while frac.count > 1 && frac.hasSuffix("0") { frac = frac.dropLast() }
  return (x < 0 ? "-" : "") + String(n / 10000) + "." + frac
}

func pad(_ s: String) -> String {
  return s + String(repeating: " ", count: max(0, 16 - s.count))
}

let angles = [-2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1_000_000]
let names = ["Degrees", "Gradians", "Mils", "Radians"]

let normal = [normalizeToDeg, normalizeToGrad, normalizeToMil, normalizeToRad]
let convert = [
  [{ $0 }, d2g, d2m, d2r],
  [g2d, { $0 }, g2m, g2r],
  [m2d, m2g, { $0 }, m2r],
  [r2d, r2g, r2m, { $0 }]
]

print(pad("Angle") + pad("Normalized") + pad("Unit") + pad("Degrees") + pad("Gradians") + pad("Mils") + "Radians")

for angle in angles {
  for i in 0..<4 {
    let n = normal[i](angle)
    print(pad(fmt(angle)) + pad(fmt(n)) + pad(names[i]) + pad(fmt(convert[i][0](n))) + pad(fmt(convert[i][1](n)))
      + pad(fmt(convert[i][2](n))) + fmt(convert[i][3](n)))
  }
}
