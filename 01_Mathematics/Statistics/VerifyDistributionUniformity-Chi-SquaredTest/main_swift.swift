// Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

/// Numerical integration method
func simpson38(_ f: (Double) -> Double, _ a: Double, _ b: Double, _ n: Int) -> Double {
  let h = (b - a) / Double(n)
  let h1 = h / 3.0
  var sum = f(a) + f(b)

  for j in stride(from: 3 * n - 1, to: 0, by: -1) {
    let l1 = j % 3 != 0 ? 3.0 : 2.0
    sum += l1 * f(a + h1 * Double(j))
  }
  return h * sum / 8.0
}

let A = 12

let coefs: [Double] = {
  var k1Factrl = 1.0
  var c = [(2.0 * Double.pi).squareRoot()]
  for k in 1..<A {
    c.append(exp(Double(A - k)) * pow(Double(A - k), Double(k) - 0.5) / k1Factrl)
    k1Factrl *= -Double(k)
  }
  return c
}()

func gammaSpouge(_ z: Double) -> Double {
  let a = Double(A)
  var accum = coefs[0]
  for k in 1..<A {
    accum += coefs[k] / (z + Double(k))
  }
  accum *= exp(-(z + a)) * pow(z + a, z + 0.5)
  return accum / z
}

func gammaIncompleteQ(_ a: Double, _ x: Double) -> Double {
  let h = 1.5e-2  // approximate integration step size
  let aa1 = a - 1
  func f0(_ t: Double) -> Double { pow(t, aa1) * exp(-t) }

  // this cuts off the tail of the integration to speed things up
  var y = aa1
  while f0(y) * (x - y) > 2.0e-8 && y < x { y += 0.4 }
  if y > x { y = x }

  return 1.0 - simpson38(f0, 0, y, Int(y / h)) / gammaSpouge(a)
}

func chi2UniformDistance(_ ds: [Int]) -> Double {
  let expected = Double(ds.reduce(0, +)) / Double(ds.count)
  var sum = 0.0
  for d in ds {
    let x = Double(d) - expected
    sum += x * x
  }
  return sum / expected
}

func chi2Probability(dof: Int, distance: Double) -> Double {
  return gammaIncompleteQ(0.5 * Double(dof), 0.5 * distance)
}

func chiIsUniform(_ dset: [Int], significance: Double) -> Bool {
  let dof = dset.count - 1
  let dist = chi2UniformDistance(dset)
  return chi2Probability(dof: dof, distance: dist) > significance
}

let dsets = [
  [199809, 200665, 199607, 200270, 199649],
  [522573, 244456, 139979, 71531, 21461],
]

for ds in dsets {
  print("Data set: \(ds)")
  let dist = chi2UniformDistance(ds)
  let dof = ds.count - 1
  print("dof: \(dof) distance: " + String(format: "%.4f", dist))
  let prob = chi2Probability(dof: dof, distance: dist)
  print("probability: " + String(format: "%.4f", prob))
  print("uniform?  " + (chiIsUniform(ds, significance: 0.05) ? "Yes" : "No"))
}
