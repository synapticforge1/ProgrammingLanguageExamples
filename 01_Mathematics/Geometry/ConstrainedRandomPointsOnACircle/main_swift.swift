// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (the Rosetta Code Swift solution draws to a window or uses its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
import Foundation

var points: [(Int, Int)] = []
for y in -15...15 {
    for x in -15...15 {
        let r2 = x * x + y * y
        if r2 >= 100 && r2 <= 225 { points.append((x, y)) }
    }
}

var grid = [[Int]](repeating: [Int](repeating: 0, count: 31), count: 31)
var state = 1
for _ in 0..<100 {
    state = state * 48271 % 2147483647
    let p = points[state % points.count]
    grid[p.1 + 15][p.0 + 15] = 1
}

var out = "P3\n31 31\n255\n"
var count = 0
for row in grid {
    out += row.map { $0 == 1 ? "255 0 255" : "0 0 0" }.joined(separator: " ") + "\n"
    count += row.reduce(0, +)
}
try! out.write(toFile: "circle.ppm", atomically: false, encoding: .utf8)
print("Wrote circle.ppm with \(count) distinct points")
