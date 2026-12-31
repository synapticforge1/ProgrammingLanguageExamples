# Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
# state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y). Mojo has no format
# spec, so the fixed decimals are printed from the value times 1e6 (coordinates) or 1e10 (distance) as an integer.
from std.math import sqrt


struct Points(Copyable, Movable):
    var xs: List[Float64]
    var ys: List[Float64]
    var keys: List[Int]

    def __init__(out self):
        self.xs = List[Float64]()
        self.ys = List[Float64]()
        self.keys = List[Int]()

    def add(mut self, x: Float64, y: Float64, key: Int):
        self.xs.append(x)
        self.ys.append(y)
        self.keys.append(key)

    def size(self) -> Int:
        return len(self.xs)


def distance(x1: Float64, y1: Float64, x2: Float64, y2: Float64) -> Float64:
    var dx = x2 - x1
    var dy = y2 - y1
    return sqrt(dx * dx + dy * dy)


# returns [index of point 1, index of point 2] into the filtered set, which is left in `s`
def closest_pair(mut s: Points) raises -> List[Float64]:
    var scale: Float64 = 100.0
    var dxi: Float64 = 0.0
    var j = 1
    while True:
        var n = s.size()
        var rp = j % n
        var xi = s.xs[rp]
        var yi = s.ys[rp]
        dxi = 2 * scale
        for p in range(n):
            if p != rp:
                var dq = distance(xi, yi, s.xs[p], s.ys[p])
                if dq < dxi:
                    dxi = dq
        var inv_b = 3 / dxi
        var mx = Int(scale * inv_b) + 1
        var hm = Dict[Int, Int]()
        for ip in range(n):
            var key = Int(s.xs[ip] * inv_b) * mx + Int(s.ys[ip] * inv_b)
            s.keys[ip] = key
            hm[key] = hm.get(key, 0) + 1
        var s2 = Points()
        var nx: List[Int] = [-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1]
        for i in range(n):
            var nn = 0
            for ofs in nx:
                nn += hm.get(s.keys[i] + ofs, 0)
                if nn > 1:
                    s2.add(s.xs[i], s.ys[i], s.keys[i])
                    break
        if s2.size() == 0:
            break
        s = s2^
        j += 1
    var n = s.size()
    var inv_b2 = 1 / dxi
    var mx2 = Int(scale * inv_b2) + 1
    var hm2 = Dict[Int, Int]()
    var next = List[Int](length=n, fill=-1)
    var i = n - 1
    while i >= 0:  # chains in ascending index order
        var key = Int(s.xs[i] * inv_b2) * mx2 + Int(s.ys[i] * inv_b2)
        s.keys[i] = key
        next[i] = hm2.get(key, -1)
        hm2[key] = i
        i -= 1
    var minimum = scale * 2
    var result: List[Float64] = []
    var nx2: List[Int] = [-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1]
    for ip in range(n):
        for ofs in nx2:
            var iq = hm2.get(s.keys[ip] + ofs, -1)
            while iq >= 0:
                if ip != iq:
                    var d1 = distance(s.xs[ip], s.ys[ip], s.xs[iq], s.ys[iq])
                    if d1 < minimum:
                        minimum = d1
                        result = [s.xs[ip], s.ys[ip], s.xs[iq], s.ys[iq]]
                iq = next[iq]
    return result^


# value * scale rounded to an integer, printed with `digits` decimals
def fixed(v: Float64, scale: Float64, digits: Int) -> String:
    var k = Int(round(v * scale))
    var unit = 1
    for _ in range(digits):
        unit *= 10
    var frac = String(k % unit)
    while frac.byte_length() < digits:
        frac = "0" + frac
    return String(k // unit) + "." + frac


def main() raises:
    var n = 20000
    var state = 1
    var points = Points()
    for _ in range(n):
        state = state * 48271 % 2147483647
        var x = Float64(state % 100000000) / 1e6
        state = state * 48271 % 2147483647
        var y = Float64(state % 100000000) / 1e6
        points.add(x, y, 0)
    var r = closest_pair(points)
    if len(r) == 4:
        print("Point 1: {X: " + fixed(r[0], 1e6, 6) + ", Y: " + fixed(r[1], 1e6, 6) + "}")
        print("Point 2: {X: " + fixed(r[2], 1e6, 6) + ", Y: " + fixed(r[3], 1e6, 6) + "}")
        print("Distance: " + fixed(distance(r[0], r[1], r[2], r[3]), 1e10, 10))
