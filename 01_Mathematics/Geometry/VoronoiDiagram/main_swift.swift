// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
import Foundation

let W = 60, H = 60, N = 12
var state = 1

func nextValue(_ limit: Int) -> Int {
    state = state * 48271 % 2147483647
    return state % limit
}

var nx = [Int](), ny = [Int](), nr = [Int](), ng = [Int](), nb = [Int]()
for _ in 0..<N {
    nx.append(nextValue(W))
    ny.append(nextValue(H))
    nr.append(nextValue(256))
    ng.append(nextValue(256))
    nb.append(nextValue(256))
}

var out = "P3\n\(W) \(H)\n255\n"
for y in 0..<H {
    var row = [String]()
    for x in 0..<W {
        var dmin = (nx[0] - x) * (nx[0] - x) + (ny[0] - y) * (ny[0] - y)
        var j = 0
        for i in 1..<N {
            let d = (nx[i] - x) * (nx[i] - x) + (ny[i] - y) * (ny[i] - y)
            if d < dmin {
                dmin = d
                j = i
            }
        }
        row.append("\(nr[j]) \(ng[j]) \(nb[j])")
    }
    out += row.joined(separator: " ") + "\n"
}
try! out.write(toFile: "voronoi.ppm", atomically: false, encoding: .utf8)
print("Wrote voronoi.ppm with \(N) sites")
