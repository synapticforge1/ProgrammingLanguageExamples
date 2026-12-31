// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Float output follows D74: the bounding box and each area estimate are rounded to 14 significant digits (fmt).
import Foundation

struct Circle {
    var x: Double
    var y: Double
    var r: Double
}

// each value rounded to 14 significant digits (D74): %.14g rounds an exact tie to the even digit; ".0" on a whole number
func fmt(_ x: Double) -> String {
    let s = String(format: "%.14g", x)
    return s.contains(".") || s.contains("e") ? s : s + ".0"
}

// Van der Corput sequence, term n in the given base
func vdc(_ n0: Int, _ base: Int) -> Double {
    var n = n0
    var v = 0.0
    var denom = 1.0
    while n > 0 {
        denom *= Double(base)
        let rem = n % base
        n /= base
        v += Double(rem) / denom
    }
    return v
}

func boundingBox(_ cs: [Circle]) -> (Double, Double, Double, Double) {
    var minx = Double.infinity, maxx = -Double.infinity
    var miny = Double.infinity, maxy = -Double.infinity
    for c in cs {
        minx = min(minx, c.x - c.r)
        maxx = max(maxx, c.x + c.r)
        miny = min(miny, c.y - c.r)
        maxy = max(maxy, c.y + c.r)
    }
    return (minx, maxx, miny, maxy)
}

func circleIsInCircle(_ c1: Circle, _ c2: Circle) -> Bool {
    let dx = c2.x - c1.x
    let dy = c2.y - c1.y
    return dx * dx + dy * dy <= (c1.r - c2.r) * (c1.r - c2.r)
}

func removeCoveredCircles(_ cs: inout [Circle]) {
    var i = 0
    while i < cs.count {
        var j = cs.count - 1
        while j > i {
            if circleIsInCircle(cs[i], cs[j]) {
                cs.remove(at: j)
            }
            j -= 1
        }
        i += 1
    }
}

var circles: [Circle] = [
    Circle(x: 1.6417233788, y: 1.6121789534, r: 0.0848270516),
    Circle(x: -1.4944608174, y: 1.2077959613, r: 1.1039549836),
    Circle(x: 0.6110294452, y: -0.6907087527, r: 0.9089162485),
    Circle(x: 0.3844862411, y: 0.2923344616, r: 0.2375743054),
    Circle(x: -0.2495892950, y: -0.3832854473, r: 1.0845181219),
    Circle(x: 1.7813504266, y: 1.6178237031, r: 0.8162655711),
    Circle(x: -0.1985249206, y: -0.8343333301, r: 0.0538864941),
    Circle(x: -1.7011985145, y: -0.1263820964, r: 0.4776976918),
    Circle(x: -0.4319462812, y: 1.4104420482, r: 0.7886291537),
    Circle(x: 0.2178372997, y: -0.9499557344, r: 0.0357871187),
    Circle(x: -0.6294854565, y: -1.3078893852, r: 0.7653357688),
    Circle(x: 1.7952608455, y: 0.6281269104, r: 0.2727652452),
    Circle(x: 1.4168575317, y: 1.0683357171, r: 1.1016025378),
    Circle(x: 1.4637371396, y: 0.9463877418, r: 1.1846214562),
    Circle(x: -0.5263668798, y: 1.7315156631, r: 1.4428514068),
    Circle(x: -1.2197352481, y: 0.9144146579, r: 1.0727263474),
    Circle(x: -0.1389358881, y: 0.1092805780, r: 0.7350208828),
    Circle(x: 1.5293954595, y: 0.0030278255, r: 1.2472867347),
    Circle(x: -0.5258728625, y: 1.3782633069, r: 1.3495508831),
    Circle(x: -0.1403562064, y: 0.2437382535, r: 1.3804956588),
    Circle(x: 0.8055826339, y: -0.0482092025, r: 0.3327165165),
    Circle(x: -0.6311979224, y: 0.7184578971, r: 0.2491045282),
    Circle(x: 1.4685857879, y: -0.8347049536, r: 1.3670667538),
    Circle(x: -0.6855727502, y: 1.6465021616, r: 1.0593087096),
    Circle(x: 0.0152957411, y: 0.0638919221, r: 0.9771215985)
]
circles.sort { $0.r > $1.r }

print("Originally \(circles.count) circles")
let bb = boundingBox(circles)
print("Bounding box: (\(fmt(bb.0)), \(fmt(bb.1)), \(fmt(bb.2)), \(fmt(bb.3)))")
removeCoveredCircles(&circles)
print("  down to \(circles.count)  due to some being wholly covered by others")

let (minx, maxx, miny, maxy) = boundingBox(circles)
let circles2 = circles.map { Circle(x: $0.x - minx, y: $0.y - miny, r: $0.r * $0.r) }
let scalex = maxx - minx
let scaley = maxy - miny
var pcount = 0
var inside = 0
var last = ""

while true {
    pcount += 1
    let px = vdc(pcount - 1, 2) * scalex
    let py = vdc(pcount - 1, 3) * scaley
    for c in circles2 {
        let dx = px - c.x
        let dy = py - c.y
        if dx * dx + dy * dy <= c.r {
            inside += 1
            break
        }
    }
    if pcount % 100000 == 0 {
        let area = (Double(inside) / Double(pcount)) * scalex * scaley
        print("Points: " + String(repeating: " ", count: 8 - String(pcount).count) + "\(pcount), Area estimate: \(fmt(area))")
        let cur = String(format: "%.4f", area)
        if cur == last { break }
        last = cur
    }
}

print("The value has settled to \(last)")
