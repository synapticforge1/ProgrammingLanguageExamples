// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data (current Swift syntax, Double coordinates, printing, a Circle radius of 1 by default). See ATTRIBUTION.md.
import Foundation

class RCPoint : CustomStringConvertible {
  var x: Double
  var y: Double
  init(x: Double = 0, y: Double = 0) {
    self.x = x
    self.y = y
  }
  convenience init(p: RCPoint) {
    self.init(x:p.x, y:p.y)
  }
  var description: String {
    return String(format: "<Point x: %f y: %f>", self.x, self.y)
  }
}

class RCCircle : RCPoint {
  var r: Double
  init(p: RCPoint, r: Double = 1) {
    self.r = r
    super.init(x:p.x, y:p.y)
  }
  init(x: Double = 0, y: Double = 0, r: Double = 1) {
    self.r = r
    super.init(x:x, y:y)
  }
  convenience init(c: RCCircle) {
    self.init(x:c.x, y:c.y, r:c.r)
  }
  override var description: String {
    return String(format: "<Circle x: %f y: %f radius: %f>", x, y, r)
  }
}

let list: [RCPoint] = [
  RCPoint(), RCPoint(x:3, y:4), RCPoint(y:4), RCPoint(x:3),
  RCCircle(), RCCircle(x:3, y:4), RCCircle(x:3, y:4, r:7), RCCircle(r:10), RCCircle(x:127),
]
for q in list { print(q) }
let p = RCPoint(x:1.25, y:3.87)
print(p)
p.x = 10.81
print(p)
let c = RCCircle(p:p, r:21.4)
print(c)
c.x = 1.0
print(c)
