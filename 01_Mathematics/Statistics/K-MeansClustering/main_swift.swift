// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each.
import Foundation

var state = 1

func nextState() -> Int {
    state = state * 48271 % 2147483647
    return state
}

func randFloat() -> Double { Double(nextState()) / 2147483647 }

func randInt(_ n: Int) -> Int { nextState() % n }

func gauss(_ mean: Double, _ stdv: Int) -> Double {
    var total = 0
    for _ in 0..<12 { total += nextState() }
    return mean + Double(stdv) * (Double(total) / 2147483647 - 6)
}

func toGrid(_ v: Double) -> Double { (v * 16 + 0.5).rounded(.down) / 16 }

struct R2 {
    var x = 0.0, y = 0.0
}

struct R2C {
    var p: R2
    var c: Int // cluster number
}

/// The index of the nearest mean to a given point, and the distance to it.
func nearest(_ p: R2, _ mean: [R2]) -> (i: Int, d: Double) {
    var iMin = 0
    var dMin = hypot(p.x - mean[0].x, p.y - mean[0].y)
    for i in 1..<max(1, mean.count) {
        let d = hypot(p.x - mean[i].x, p.y - mean[i].y)
        if d < dMin {
            dMin = d
            iMin = i
        }
    }
    return (iMin, dMin)
}

/// The ++ part: generates the initial means for the k-means algorithm.
func kmppSeeds(_ k: Int, _ data: [R2C]) -> [R2] {
    var s = [data[randInt(data.count)].p]
    while s.count < k {
        let d2 = data.map { p -> Double in
            let dMin = nearest(p.p, s).d
            return dMin * dMin
        }
        let target = randFloat() * d2.reduce(0, +)
        var j = 0
        var sum = d2[0]
        while sum < target {
            j += 1
            sum += d2[j]
        }
        s.append(data[j].p)
    }
    return s
}

/// The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0.
func centroids(_ k: Int, _ data: [R2C]) -> (mean: [R2], len: [Int]) {
    var mean = [R2](repeating: R2(), count: k)
    var len = [Int](repeating: 0, count: k)
    for p in data {
        mean[p.c].x += p.p.x
        mean[p.c].y += p.p.y
        len[p.c] += 1
    }
    for i in 0..<k where len[i] > 0 {
        mean[i].x /= Double(len[i])
        mean[i].y /= Double(len[i])
    }
    return (mean, len)
}

/// Lloyd's algorithm
func kMeans(_ data: inout [R2C], _ seeds: [R2]) {
    for i in data.indices { data[i].c = nearest(data[i].p, seeds).i }
    var changes: Int
    repeat {
        let mean = centroids(seeds.count, data).mean
        changes = 0
        for i in data.indices {
            let cMin = nearest(data[i].p, mean).i
            if cMin != data[i].c {
                changes += 1
                data[i].c = cMin
            }
        }
    } while changes > 0
}

func kmpp(_ k: Int, _ data: inout [R2C]) {
    kMeans(&data, kmppSeeds(k, data))
}

struct ECParam {
    let k, nPoints, xBox, yBox, stdv: Int
}

/// k origin points are picked in a box; the data are normally distributed around them.
func genECData(_ ec: ECParam) -> ([R2], [R2C]) {
    var orig: [R2] = []
    var data: [R2C] = []
    for i in 0..<ec.k {
        let x = randFloat() * Double(ec.xBox)
        let y = randFloat() * Double(ec.yBox)
        orig.append(R2(x: x, y: y))
        for _ in 0..<ec.nPoints / ec.k {
            let px = toGrid(gauss(x, ec.stdv))
            let py = toGrid(gauss(y, ec.stdv))
            data.append(R2C(p: R2(x: px, y: py), c: i))
        }
    }
    return (orig, data)
}

func vis(_ ec: ECParam, _ data: [R2C], _ fn: String) throws {
    let colors = (0..<ec.k).map { _ in (0..<3).map { _ in randInt(10) } }
    let width = ec.xBox + 2 * ec.stdv
    let height = ec.yBox + 2 * ec.stdv
    var im = [[Int]](repeating: [9, 9, 9], count: width * height)
    for p in data {
        let imx = Int(p.p.x.rounded(.down)) + ec.stdv
        let imy = Int((Double(ec.yBox) - p.p.y).rounded(.down)) + ec.stdv
        if imx >= 0 && imx < width && imy >= 0 && imy < height { im[imy * width + imx] = colors[p.c] }
    }
    var out = "P3\n\(width) \(height)\n9\n"
    var checksum = 0
    for (i, rgb) in im.enumerated() {
        out += "\(rgb[0]) \(rgb[1]) \(rgb[2])" + ((i + 1) % width == 0 ? "\n" : " ")
        for v in rgb { checksum = (checksum * 31 + v) % 1000003 }
    }
    try out.write(toFile: fn, atomically: false, encoding: .utf8)
    print("Wrote \(fn): \(width)x\(height), checksum \(checksum)")
}

let ec = ECParam(k: 6, nPoints: 30000, xBox: 300, yBox: 200, stdv: 30)

var (origin, data) = genECData(ec)
try vis(ec, data, "origin.ppm")
print("\nData set origins:\n    x      y")
for o in origin { print(String(format: "%5.1f  %5.1f", o.x, o.y)) }

kmpp(ec.k, &data)

print("\nCluster centroids, mean distance from centroid, number of points:")
print("    x      y  distance  points")
let (cent, len) = centroids(ec.k, data)
var dist = [Double](repeating: 0, count: ec.k)
for p in data { dist[p.c] += hypot(p.p.x - cent[p.c].x, p.p.y - cent[p.c].y) }
for i in 0..<ec.k {
    let mean = len[i] == 0 ? 0.0 : dist[i] / Double(len[i])
    print(String(format: "%5.1f  %5.1f  %8.1f  %6d", cent[i].x, cent[i].y, mean, len[i]))
}
print()
try vis(ec, data, "clusters.ppm")
