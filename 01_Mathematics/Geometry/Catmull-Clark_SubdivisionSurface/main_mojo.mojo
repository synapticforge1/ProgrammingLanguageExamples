# Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# The mesh is a list of points (x, y, z in one flat list) and a list of quad faces (four indexes each), as in the Python and Go solutions.
# Mojo has no "%.14g" formatter, so the D74 rounding (14 significant digits, ties to even) is done by hand: scale by a
# power of ten built by repeated multiplication (Mojo's ** is not exact for powers of ten) so 14 digits stay before the
# point, round half even, scale back; String(Float64) then gives the shortest form with ".0" on a whole number, like Python's repr.
from std.math import floor


def round14(x: Float64) -> Float64:
    var a = x if x > 0.0 else -x
    var s = 1.0
    while a * s < 1.0e13:
        s *= 10.0
    while a * s >= 1.0e14:
        s /= 10.0
    var v = a * s
    var fl = floor(v)
    var d = v - fl
    var r = fl
    if d > 0.5 or (d == 0.5 and Int(fl) % 2 == 1):
        r = fl + 1.0
    var out = r / s
    return out if x > 0.0 else -out


def fmt(x: Float64) -> String:
    if x == 0.0:
        return "0.0"
    return String(round14(x))


struct Mesh(Copyable, Movable):
    var p: List[Float64]
    var f: List[Int]
    var np: Int
    var nf: Int

    def __init__(out self, var p: List[Float64], var f: List[Int], np: Int, nf: Int):
        self.p = p^
        self.f = f^
        self.np = np
        self.nf = nf


def imin(a: Int, b: Int) -> Int:
    return a if a < b else b


def imax(a: Int, b: Int) -> Int:
    return b if a < b else a


# one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
def subdivide(m: Mesh) -> Mesh:
    var np = m.np
    var nf = m.nf

    # face point: average of the face's points
    var fp = List[Float64](length=3 * nf, fill=0.0)
    for f in range(nf):
        for j in range(3):
            var s = 0.0
            for k in range(4):
                s += m.p[3 * m.f[4 * f + k] + j]
            fp[3 * f + j] = s / 4

    # edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
    var keys: List[Int] = []
    for f in range(nf):
        for k in range(4):
            var a = m.f[4 * f + k]
            var b = m.f[4 * f + (k + 1) % 4]
            keys.append((imin(a, b) * 1000 + imax(a, b)) * 1000 + f)
    sort(keys)
    var elo: List[Int] = []
    var ehi: List[Int] = []
    var ec: List[Float64] = []
    var ep: List[Float64] = []
    var i = 0
    while i < len(keys):
        var lo = keys[i] // 1000000
        var hi = keys[i] // 1000 % 1000
        var f1 = keys[i] % 1000
        var f2 = f1
        if i + 1 < len(keys) and keys[i + 1] // 1000 == keys[i] // 1000:
            f2 = keys[i + 1] % 1000
            i += 2
        else:
            i += 1
        elo.append(lo)
        ehi.append(hi)
        for j in range(3):
            var s = m.p[3 * lo + j] + m.p[3 * hi + j]
            var c = s / 2
            var t = fp[3 * f1 + j] + fp[3 * f2 + j]
            var cfp = t / 2
            var u = c + cfp
            ec.append(c)
            ep.append(u / 2)
    var ne = len(elo)

    # sums of the face points and of the edge centers around each point
    var tf = List[Float64](length=3 * np, fill=0.0)
    var te = List[Float64](length=3 * np, fill=0.0)
    var cf = List[Int](length=np, fill=0)
    var ce = List[Int](length=np, fill=0)
    for f in range(nf):
        for k in range(4):
            var v = m.f[4 * f + k]
            for j in range(3):
                tf[3 * v + j] = tf[3 * v + j] + fp[3 * f + j]
            cf[v] += 1
    for e in range(ne):
        for w in range(2):
            var v = elo[e] if w == 0 else ehi[e]
            for j in range(3):
                te[3 * v + j] = te[3 * v + j] + ec[3 * e + j]
            ce[v] += 1

    # new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
    var newp = List[Float64](length=3 * (np + nf + ne), fill=0.0)
    for v in range(np):
        var n = Float64(cf[v])
        var m1 = (n - 3.0) / n
        var m2 = 1.0 / n
        var m3 = 2.0 / n
        for j in range(3):
            var afp = tf[3 * v + j] / Float64(cf[v])
            var ame = te[3 * v + j] / Float64(ce[v])
            var p1 = m.p[3 * v + j] * m1
            var p2 = afp * m2
            var p3 = ame * m3
            var p4 = p1 + p2
            newp[3 * v + j] = p4 + p3
    for f in range(nf):
        for j in range(3):
            newp[3 * (np + f) + j] = fp[3 * f + j]
    for e in range(ne):
        for j in range(3):
            newp[3 * (np + nf + e) + j] = ep[3 * e + j]

    # each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
    var newf: List[Int] = []
    for f in range(nf):
        var q: List[Int] = [0, 0, 0, 0]
        var ed: List[Int] = [-1, -1, -1, -1]
        for k in range(4):
            var a = m.f[4 * f + k]
            var b = m.f[4 * f + (k + 1) % 4]
            var lo = imin(a, b)
            var hi = imax(a, b)
            q[k] = a
            for e in range(ne):
                if elo[e] == lo and ehi[e] == hi:
                    ed[k] = np + nf + e
                    break
        for k in range(4):
            newf.append(q[k])
            newf.append(ed[k])
            newf.append(np + f)
            newf.append(ed[(k + 3) % 4])
    return Mesh(newp^, newf^, np + nf + ne, 4 * nf)


def main():
    var p0: List[Float64] = [
        -1.0, 1.0, 1.0, -1.0, -1.0, 1.0, 1.0, -1.0, 1.0, 1.0, 1.0, 1.0,
        1.0, -1.0, -1.0, 1.0, 1.0, -1.0, -1.0, -1.0, -1.0, -1.0, 1.0, -1.0,
    ]
    var f0: List[Int] = [0, 1, 2, 3, 3, 2, 4, 5, 5, 4, 6, 7, 7, 0, 3, 5, 7, 6, 1, 0, 6, 1, 2, 4]
    var m = Mesh(p0^, f0^, 8, 6)
    print("Catmull-Clark subdivision of a cube, 2 iterations")
    for it in range(1, 3):
        m = subdivide(m)
        print("iteration " + String(it) + ": " + String(m.np) + " points, " + String(m.nf) + " faces")
    print("points")
    for i in range(m.np):
        print(i, fmt(m.p[3 * i]), fmt(m.p[3 * i + 1]), fmt(m.p[3 * i + 2]))
    print("faces")
    for i in range(m.nf):
        print(i, m.f[4 * i], m.f[4 * i + 1], m.f[4 * i + 2], m.f[4 * i + 3])
