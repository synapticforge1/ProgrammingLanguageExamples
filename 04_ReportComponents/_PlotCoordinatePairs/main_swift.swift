// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func plot(path: String, x: [Int], y10: [Int]) throws {
    var lines: [String] = [
        "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">",
        "<rect width=\"400\" height=\"300\" fill=\"white\"/>",
        "<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>",
        "<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>",
    ]
    for xi in x {
        lines.append("<text x=\"\(40 + 36 * xi)\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">\(xi)</text>")
    }
    for v in stride(from: 0, through: 200, by: 50) {
        lines.append("<text x=\"34\" y=\"\(260 - v * 12 / 10 + 4)\" font-size=\"11\" text-anchor=\"end\">\(v)</text>")
    }
    let pts = x.indices.map { "\(40 + 36 * x[$0]),\(260 - (y10[$0] * 12 + 50) / 100)" }
    lines.append("<polyline fill=\"none\" stroke=\"blue\" points=\"\(pts.joined(separator: " "))\"/>")
    for i in x.indices {
        lines.append("<circle cx=\"\(40 + 36 * x[i])\" cy=\"\(260 - (y10[i] * 12 + 50) / 100)\" r=\"3\" fill=\"red\"/>")
    }
    lines.append("</svg>")
    try (lines.joined(separator: "\n") + "\n").write(toFile: path, atomically: true, encoding: .utf8)
}

let x = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
// y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
let y10 = [27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800]
try plot(path: "plot.svg", x: x, y10: y10)
print("Wrote plot.svg with \(x.count) points")
