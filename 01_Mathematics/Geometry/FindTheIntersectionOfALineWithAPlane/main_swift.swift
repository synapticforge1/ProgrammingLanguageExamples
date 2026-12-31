// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func dot(_ a: [Double], _ b: [Double]) -> Double {
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
}

func linePlaneCollision(_ planeNormal: [Double], _ planePoint: [Double], _ rayDirection: [Double], _ rayPoint: [Double], epsilon: Double = 1e-6) -> [Double]? {
    let ndotu = dot(planeNormal, rayDirection)
    if abs(ndotu) < epsilon {
        return nil // no intersection or line is within plane
    }

    let w = (0..<3).map { rayPoint[$0] - planePoint[$0] }
    let si = -dot(planeNormal, w) / ndotu
    return (0..<3).map { w[$0] + si * rayDirection[$0] + planePoint[$0] }
}

// Double's description is the shortest form with ".0" on a whole number, like Python's repr; -0.0 is shown as 0.0
func fmt(_ x: Double) -> String {
    return "\(x == 0 ? 0.0 : x)"
}

// Define plane
let planeNormal = [0.0, 0.0, 1.0]
let planePoint = [0.0, 0.0, 5.0] // Any point on the plane

// Define ray
let rayDirection = [0.0, -1.0, -1.0]
let rayPoint = [0.0, 0.0, 10.0] // Any point along the ray

if let psi = linePlaneCollision(planeNormal, planePoint, rayDirection, rayPoint) {
    print("intersection at [\(psi.map(fmt).joined(separator: ", "))]")
}
