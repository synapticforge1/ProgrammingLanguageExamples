// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Foundation

func compose<A,B,C>(f: @escaping (B) -> C, g: @escaping (A) -> B) -> (A) -> C {
  return { f(g($0)) }
}

let sin_asin = compose(f: { (x: Double) -> Double in sin(x) }, g: { (x: Double) -> Double in asin(x) })
let cos_acos = compose(f: { (x: Double) -> Double in cos(x) }, g: { (x: Double) -> Double in acos(x) })
let cube_root = compose(f: { (x: Double) -> Double in pow(x, 3.0) }, g: { (x: Double) -> Double in pow(x, 1.0 / 3.0) })
let r = [sin_asin(0.5), cos_acos(0.5), cube_root(0.5)]
print("[" + r.map { String(format: "%.14g", $0) }.joined(separator: ", ") + "]")
