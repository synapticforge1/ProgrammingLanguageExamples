// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data and output format (the lines of main_py.py; its result is now the error text of main_py instead of "No ans", the order of the checks follows main_py, the two circles print in main_py order, and the diameter case gives two equal circles; each value rounded to 14 significant digits with %.14g, D74). See ATTRIBUTION.md.
import Foundation

// each value rounded to 14 significant digits (D74): %.14g rounds an exact tie to the even digit; ".0" on a whole number
func fmt(_ x: Double) -> String {
  let s = String(format: "%.14g", x)
  return s.contains(".") || s.contains("e") ? s : s + ".0"
}

struct Point: Equatable {
  var x: Double
  var y: Double
}

struct Circle {
  var center: Point
  var radius: Double

  static func circleBetween(
    _ p1: Point,
    _ p2: Point,
    withRadius radius: Double
  ) -> (Circle, Circle?)? {
    func applyPoint(_ p1: Point, _ p2: Point, op: (Double, Double) -> Double) -> Point {
      return Point(x: op(p1.x, p2.x), y: op(p1.y, p2.y))
    }

    func mul2(_ p: Point, mul: Double) -> Point {
      return Point(x: p.x * mul, y: p.y * mul)
    }

    func div2(_ p: Point, div: Double) -> Point {
      return Point(x: p.x / div, y: p.y / div)
    }

    func norm(_ p: Point) -> Point {
      return div2(p, div: (p.x * p.x + p.y * p.y).squareRoot())
    }

    let diameter = 2 * radius
    let pq = applyPoint(p1, p2, op: -)
    let magPQ = (pq.x * pq.x + pq.y * pq.y).squareRoot()

    guard diameter >= magPQ else {
      return nil
    }

    let midpoint = div2(applyPoint(p1, p2, op: +), div: 2)
    let halfPQ = magPQ / 2
    let magMidC = abs(radius * radius - halfPQ * halfPQ).squareRoot()
    let midC = mul2(norm(Point(x: -pq.y, y: pq.x)), mul: magMidC)
    let center1 = applyPoint(midpoint, midC, op: +)
    let center2 = applyPoint(midpoint, midC, op: -)

    return (Circle(center: center1, radius: radius), Circle(center: center2, radius: radius))
  }
}

func showPt(_ p: Point) -> String { return "Pt(x=\(fmt(p.x)), y=\(fmt(p.y)))" }
func showCircle(_ c: Circle) -> String { return "Circle(x=\(fmt(c.center.x)), y=\(fmt(c.center.y)), r=\(fmt(abs(c.radius))))" }

let testCases = [
  (Point(x: 0.1234, y: 0.9876), Point(x: 0.8765, y: 0.2345), 2.0),
  (Point(x: 0.0000, y: 2.0000), Point(x: 0.0000, y: 0.0000), 1.0),
  (Point(x: 0.1234, y: 0.9876), Point(x: 0.1234, y: 0.9876), 2.0),
  (Point(x: 0.1234, y: 0.9876), Point(x: 0.8765, y: 0.2345), 0.5),
  (Point(x: 0.1234, y: 0.9876), Point(x: 0.1234, y: 0.9876), 0.0)
]

for testCase in testCases {
  print("Through points:\n  \(showPt(testCase.0)),\n  \(showPt(testCase.1))\n  and radius \(String(format: "%f", testCase.2))\nYou can construct the following circles:")
  if testCase.2 == 0 {
    print("  ERROR: radius of zero\n")
  } else if testCase.0 == testCase.1 {
    print("  ERROR: coincident points gives infinite number of Circles\n")
  } else {
    switch Circle.circleBetween(testCase.0, testCase.1, withRadius: testCase.2) {
    case nil:
      print("  ERROR: separation of points > diameter\n")
    case (let circle1, let circle2?)?:
      print("  \(showCircle(circle2))\n  \(showCircle(circle1))\n")
    case (_, nil)?:
      break
    }
  }
}
