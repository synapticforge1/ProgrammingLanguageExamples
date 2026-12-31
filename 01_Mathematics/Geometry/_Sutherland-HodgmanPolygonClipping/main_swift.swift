// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data and output: it prints the vertices (each value rounded to 14 significant digits with %.14g, D74) and writes plot.svg (D16). See ATTRIBUTION.md.
import Foundation

struct Point {
  var x: Double
  var y: Double
}

struct Polygon {
  var points: [Point]

  init(points: [Point]) {
    self.points = points
  }

  init(points: [(Double, Double)]) {
    self.init(points: points.map({ Point(x: $0.0, y: $0.1) }))
  }
}

func isInside(_ p1: Point, _ p2: Point, _ p3: Point) -> Bool {
  (p3.x - p2.x) * (p1.y - p2.y) > (p3.y - p2.y) * (p1.x - p2.x)
}

func computeIntersection(_ p1: Point, _ p2: Point, _ s: Point, _ e: Point) -> Point {
  let dc = Point(x: p1.x - p2.x, y: p1.y - p2.y)
  let dp = Point(x: s.x - e.x, y: s.y - e.y)
  let n1 = p1.x * p2.y - p1.y * p2.x
  let n2 = s.x * e.y - s.y * e.x
  let n3 = 1.0 / (dc.x * dp.y - dc.y * dp.x)

  return Point(x: (n1 * dp.x - n2 * dc.x) * n3, y: (n1 * dp.y - n2 * dc.y) * n3)
}

func sutherlandHodgmanClip(subjPoly: Polygon, clipPoly: Polygon) -> Polygon {
  var ring = subjPoly.points
  var p1 = clipPoly.points.last!

  for p2 in clipPoly.points {
    let input = ring
    var s = input.last!

    ring = []

    for e in input {
      if isInside(e, p1, p2) {
        if !isInside(s, p1, p2) {
          ring.append(computeIntersection(p1, p2, s, e))
        }

        ring.append(e)
      } else if isInside(s, p1, p2) {
        ring.append(computeIntersection(p1, p2, s, e))
      }

      s = e
    }

    p1 = p2
  }

  return Polygon(points: ring)
}

// %.14g rounds an exact tie to the even digit; ".0" on a whole number (Python's repr)
func fmt(_ x: Double) -> String {
  let s = String(format: "%.14g", x)
  return s.contains(".") || s.contains("e") ? s : s + ".0"
}

// hundredths as an integer, so every language writes the same text: 116.67
func svgPath(_ poly: Polygon) -> String {
  var parts: [String] = []
  for (i, p) in poly.points.enumerated() {
    let x = Int((p.x * 100 + 0.5).rounded(.down))
    let y = Int((p.y * 100 + 0.5).rounded(.down))
    parts.append(String(format: "%@ %d.%02d %d.%02d", i == 0 ? "M" : "L", x / 100, x % 100, y / 100, y % 100))
  }
  return parts.joined(separator: " ") + " Z"
}

let subj = Polygon(points: [
  (50.0, 150.0),
  (200.0, 50.0),
  (350.0, 150.0),
  (350.0, 300.0),
  (250.0, 300.0),
  (200.0, 250.0),
  (150.0, 350.0),
  (100.0, 250.0),
  (100.0, 200.0)
])

let clip = Polygon(points: [
  (100.0, 100.0),
  (300.0, 100.0),
  (300.0, 300.0),
  (100.0, 300.0)
])

let result = sutherlandHodgmanClip(subjPoly: subj, clipPoly: clip)

print("Clipped polygon:")
for p in result.points {
  print("(\(fmt(p.x)), \(fmt(p.y)))")
}

let svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n" +
  "<rect width=\"400\" height=\"400\" fill=\"white\"/>\n" +
  "<path d=\"\(svgPath(subj))\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n" +
  "<path d=\"\(svgPath(clip))\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n" +
  "<path d=\"\(svgPath(result))\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n" +
  "</svg>\n"
FileManager.default.createFile(atPath: "plot.svg", contents: svg.data(using: .utf8))
print("Wrote plot.svg")
