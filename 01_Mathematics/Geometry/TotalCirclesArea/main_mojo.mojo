# Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no "%.14g" or "%.4f" formatter, so the D74 rounding (14 significant digits, ties to even) is done by hand: scale by
# a power of ten (built by multiplication, since ** is not exact) so 14 digits stay before the point, round half even, scale
# back; String(Float64) then gives the shortest form with ".0" on a whole number, like Python's repr. The 4-decimal check
# value is the area times 10000 rounded to an integer, printed as digits.
from std.math import floor


def round14(x: Float64) -> Float64:
    var a = x if x > 0.0 else -x
    var s: Float64 = 1.0
    while a * s < 1.0e13:
        s *= 10.0
    while a * s >= 1.0e14:
        s /= 10.0
    var v = a * s
    var n = floor(v)
    var d = v - n
    if d > 0.5 or (d == 0.5 and Int(n) % 2 == 1):
        n += 1.0
    var out = n / s
    return out if x > 0.0 else -out


def fmt(x: Float64) -> String:
    return String(round14(x))


# the area with 4 decimals, as Python's "%.4f"
def fixed4(x: Float64) -> String:
    var scaled = Int(floor(x * 10000.0 + 0.5))
    var frac = String(scaled % 10000)
    while frac.byte_length() < 4:
        frac = "0" + frac
    return String(scaled // 10000) + "." + frac


# Van der Corput sequence, term n in the given base
def vdc(n0: Int, base: Int) -> Float64:
    var n = n0
    var v: Float64 = 0.0
    var denom: Float64 = 1.0
    while n > 0:
        denom *= Float64(base)
        var rem = n % base
        n //= base
        v += Float64(rem) / denom
    return v


struct Circles(Copyable, Movable):
    var xs: List[Float64]
    var ys: List[Float64]
    var rs: List[Float64]

    def __init__(out self):
        self.xs = List[Float64]()
        self.ys = List[Float64]()
        self.rs = List[Float64]()

    def add(mut self, x: Float64, y: Float64, r: Float64):
        self.xs.append(x)
        self.ys.append(y)
        self.rs.append(r)

    def size(self) -> Int:
        return len(self.xs)

    # [min x, max x, min y, max y]
    def bounding_box(self) -> List[Float64]:
        var minx: Float64 = 1e300
        var maxx: Float64 = -1e300
        var miny: Float64 = 1e300
        var maxy: Float64 = -1e300
        for i in range(self.size()):
            minx = min(minx, self.xs[i] - self.rs[i])
            maxx = max(maxx, self.xs[i] + self.rs[i])
            miny = min(miny, self.ys[i] - self.rs[i])
            maxy = max(maxy, self.ys[i] + self.rs[i])
        return [minx, maxx, miny, maxy]

    def is_in_circle(self, i: Int, j: Int) -> Bool:
        var dx = self.xs[j] - self.xs[i]
        var dy = self.ys[j] - self.ys[i]
        return dx * dx + dy * dy <= (self.rs[i] - self.rs[j]) * (self.rs[i] - self.rs[j])

    def remove_covered(mut self):
        var i = 0
        while i < self.size():
            var j = self.size() - 1
            while j > i:
                if self.is_in_circle(i, j):
                    _ = self.xs.pop(j)
                    _ = self.ys.pop(j)
                    _ = self.rs.pop(j)
                j -= 1
            i += 1


def main():
    var data: List[Float64] = [
        1.6417233788, 1.6121789534, 0.0848270516,
        -1.4944608174, 1.2077959613, 1.1039549836,
        0.6110294452, -0.6907087527, 0.9089162485,
        0.3844862411, 0.2923344616, 0.2375743054,
        -0.2495892950, -0.3832854473, 1.0845181219,
        1.7813504266, 1.6178237031, 0.8162655711,
        -0.1985249206, -0.8343333301, 0.0538864941,
        -1.7011985145, -0.1263820964, 0.4776976918,
        -0.4319462812, 1.4104420482, 0.7886291537,
        0.2178372997, -0.9499557344, 0.0357871187,
        -0.6294854565, -1.3078893852, 0.7653357688,
        1.7952608455, 0.6281269104, 0.2727652452,
        1.4168575317, 1.0683357171, 1.1016025378,
        1.4637371396, 0.9463877418, 1.1846214562,
        -0.5263668798, 1.7315156631, 1.4428514068,
        -1.2197352481, 0.9144146579, 1.0727263474,
        -0.1389358881, 0.1092805780, 0.7350208828,
        1.5293954595, 0.0030278255, 1.2472867347,
        -0.5258728625, 1.3782633069, 1.3495508831,
        -0.1403562064, 0.2437382535, 1.3804956588,
        0.8055826339, -0.0482092025, 0.3327165165,
        -0.6311979224, 0.7184578971, 0.2491045282,
        1.4685857879, -0.8347049536, 1.3670667538,
        -0.6855727502, 1.6465021616, 1.0593087096,
        0.0152957411, 0.0638919221, 0.9771215985
    ]
    var circles = Circles()
    for i in range(25):
        circles.add(data[3 * i], data[3 * i + 1], data[3 * i + 2])

    # insertion sort, largest radius first (stable)
    for i in range(1, circles.size()):
        var kx = circles.xs[i]
        var ky = circles.ys[i]
        var kr = circles.rs[i]
        var j = i - 1
        while j >= 0 and circles.rs[j] < kr:
            circles.xs[j + 1] = circles.xs[j]
            circles.ys[j + 1] = circles.ys[j]
            circles.rs[j + 1] = circles.rs[j]
            j -= 1
        circles.xs[j + 1] = kx
        circles.ys[j + 1] = ky
        circles.rs[j + 1] = kr

    print("Originally " + String(circles.size()) + " circles")
    var bb = circles.bounding_box()
    print("Bounding box: (" + fmt(bb[0]) + ", " + fmt(bb[1]) + ", " + fmt(bb[2]) + ", " + fmt(bb[3]) + ")")
    circles.remove_covered()
    print("  down to " + String(circles.size()) + "  due to some being wholly covered by others")

    bb = circles.bounding_box()
    var minx = bb[0]
    var miny = bb[2]
    var scalex = bb[1] - bb[0]
    var scaley = bb[3] - bb[2]
    var n = circles.size()
    var cx = List[Float64]()
    var cy = List[Float64]()
    var cr2 = List[Float64]()
    for i in range(n):
        cx.append(circles.xs[i] - minx)
        cy.append(circles.ys[i] - miny)
        cr2.append(circles.rs[i] * circles.rs[i])

    var pcount = 0
    var inside = 0
    var last = String("")
    while True:
        pcount += 1
        var px = vdc(pcount - 1, 2) * scalex
        var py = vdc(pcount - 1, 3) * scaley
        for k in range(n):
            var dx = px - cx[k]
            var dy = py - cy[k]
            if dx * dx + dy * dy <= cr2[k]:
                inside += 1
                break
        if pcount % 100000 == 0:
            var area = (Float64(inside) / Float64(pcount)) * scalex * scaley
            var num = String(pcount)
            while num.byte_length() < 8:
                num = " " + num
            print("Points: " + num + ", Area estimate: " + fmt(area))
            var cur = fixed4(area)
            if cur == last:
                break
            last = cur

    print("The value has settled to " + last)
