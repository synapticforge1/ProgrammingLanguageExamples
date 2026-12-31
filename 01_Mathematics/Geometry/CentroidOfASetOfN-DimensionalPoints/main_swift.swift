// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func centroid(_ pts: [[Double]]) -> [Double] {
    let n = pts.count
    let d = pts[0].count
    var ctr = [Double](repeating: 0.0, count: d)
    for j in 0..<d {
        for i in 0..<n {
            ctr[j] += pts[i][j]
        }
        ctr[j] /= Double(n)
    }
    return ctr
}

// Swift's Double description is the shortest round-trip form with ".0" on a whole number, like Python's repr
func braces(_ v: [Double]) -> String {
    return "{" + v.map { "\($0)" }.joined(separator: ", ") + "}"
}

let sets: [[[Double]]] = [
    [[1.0], [2.0], [3.0]],
    [[8.0, 2.0], [0.0, 0.0]],
    [[5.0, 5.0, 0.0], [10.0, 10.0, 0.0]],
    [[1.0, 3.1, 6.5], [-2.0, -5.0, 3.4], [-7.0, -4.0, 9.0], [2.0, 0.0, 3.0]],
    [[0.0, 0.0, 0.0, 0.0, 1.0], [0.0, 0.0, 0.0, 1.0, 0.0], [0.0, 0.0, 1.0, 0.0, 0.0], [0.0, 1.0, 0.0, 0.0, 0.0]],
]
for pts in sets {
    print("{" + pts.map { braces($0) }.joined(separator: ", ") + "} => Centroid: " + braces(centroid(pts)))
}
