# Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: nodes live in parallel lists and refer to each other by index (-1 is "no node"), and the
# "%.6f" formatting is done by hand; the algorithm and its output are those of main_py.py.
from std.math import sqrt, inf


struct KdTree(Movable):
    var pts: List[List[Float64]]
    var node_pt: List[Int]
    var node_split: List[Int]
    var node_left: List[Int]
    var node_right: List[Int]
    var root: Int
    var lo: List[Float64]
    var hi: List[Float64]

    def __init__(
        out self,
        var pts: List[List[Float64]],
        var lo: List[Float64],
        var hi: List[Float64],
    ):
        self.pts = pts^
        self.node_pt = List[Int]()
        self.node_split = List[Int]()
        self.node_left = List[Int]()
        self.node_right = List[Int]()
        self.lo = lo^
        self.hi = hi^
        self.root = -1
        var idx = List[Int]()
        for i in range(len(self.pts)):
            idx.append(i)
        self.root = self.build(0, idx^)

    def sort_by(self, mut idx: List[Int], split: Int):
        # stable insertion sort of point indices by one coordinate
        for i in range(1, len(idx)):
            var v = idx[i]
            var key = self.pts[v][split]
            var j = i - 1
            while j >= 0 and self.pts[idx[j]][split] > key:
                idx[j + 1] = idx[j]
                j -= 1
            idx[j + 1] = v

    def build(mut self, split: Int, var idx: List[Int]) -> Int:
        if len(idx) == 0:
            return -1
        self.sort_by(idx, split)
        var m = len(idx) // 2
        var d = self.pts[idx[m]][split]
        while m + 1 < len(idx) and self.pts[idx[m + 1]][split] == d:
            m += 1
        var pivot = idx[m]
        var s2 = (split + 1) % len(self.pts[pivot])  # cycle coordinates
        var left = List[Int]()
        var right = List[Int]()
        for i in range(m):
            left.append(idx[i])
        for i in range(m + 1, len(idx)):
            right.append(idx[i])
        var l = self.build(s2, left^)
        var r = self.build(s2, right^)
        self.node_pt.append(pivot)
        self.node_split.append(split)
        self.node_left.append(l)
        self.node_right.append(r)
        return len(self.node_pt) - 1


struct T3(Copyable, Movable):
    var nearest: List[Float64]
    var dist_sqd: Float64
    var nodes_visited: Int

    def __init__(
        out self, var nearest: List[Float64], dist_sqd: Float64, nodes_visited: Int
    ):
        self.nearest = nearest^
        self.dist_sqd = dist_sqd
        self.nodes_visited = nodes_visited


def sqd(p1: List[Float64], p2: List[Float64]) -> Float64:
    var s = 0.0
    for i in range(len(p1)):
        s += (p1[i] - p2[i]) ** 2
    return s


def nn(
    t: KdTree,
    kd: Int,
    target: List[Float64],
    hr_lo: List[Float64],
    hr_hi: List[Float64],
    max_dist_sqd_in: Float64,
    k: Int,
) -> T3:
    if kd == -1:
        var zeros = List[Float64]()
        for _ in range(k):
            zeros.append(0.0)
        return T3(zeros^, inf[DType.float64](), 0)

    var max_dist_sqd = max_dist_sqd_in
    var nodes_visited = 1
    var s = t.node_split[kd]
    var pivot = t.pts[t.node_pt[kd]].copy()
    var left_lo = hr_lo.copy()
    var left_hi = hr_hi.copy()
    var right_lo = hr_lo.copy()
    var right_hi = hr_hi.copy()
    left_hi[s] = pivot[s]
    right_lo[s] = pivot[s]

    var nearer_kd: Int
    var further_kd: Int
    var near_lo: List[Float64]
    var near_hi: List[Float64]
    var far_lo: List[Float64]
    var far_hi: List[Float64]
    if target[s] <= pivot[s]:
        nearer_kd = t.node_left[kd]
        near_lo = left_lo^
        near_hi = left_hi^
        further_kd = t.node_right[kd]
        far_lo = right_lo^
        far_hi = right_hi^
    else:
        nearer_kd = t.node_right[kd]
        near_lo = right_lo^
        near_hi = right_hi^
        further_kd = t.node_left[kd]
        far_lo = left_lo^
        far_hi = left_hi^

    var n1 = nn(t, nearer_kd, target, near_lo, near_hi, max_dist_sqd, k)
    var nearest = n1.nearest.copy()
    var dist_sqd = n1.dist_sqd
    nodes_visited += n1.nodes_visited

    if dist_sqd < max_dist_sqd:
        max_dist_sqd = dist_sqd
    var d = (pivot[s] - target[s]) ** 2
    if d > max_dist_sqd:
        return T3(nearest^, dist_sqd, nodes_visited)
    d = sqd(pivot, target)
    if d < dist_sqd:
        nearest = pivot.copy()
        dist_sqd = d
        max_dist_sqd = dist_sqd

    var n2 = nn(t, further_kd, target, far_lo, far_hi, max_dist_sqd, k)
    nodes_visited += n2.nodes_visited
    if n2.dist_sqd < dist_sqd:
        nearest = n2.nearest.copy()
        dist_sqd = n2.dist_sqd

    return T3(nearest^, dist_sqd, nodes_visited)


def find_nearest(k: Int, t: KdTree, p: List[Float64]) -> T3:
    return nn(t, t.root, p, t.lo, t.hi, inf[DType.float64](), k)


def f6(x: Float64) -> String:
    # like Python's "%.6f" for non-negative values
    var scaled = Int(x * 1000000.0 + 0.5)
    var ip = scaled // 1000000
    var fp = String(scaled % 1000000)
    while fp.byte_length() < 6:
        fp = "0" + fp
    return String(ip) + "." + fp


def fmt(p: List[Float64]) -> String:
    var s = String("[")
    for i in range(len(p)):
        if i > 0:
            s += ", "
        s += f6(p[i])
    return s + "]"


def show_nearest(k: Int, heading: String, kd: KdTree, p: List[Float64]):
    print(heading + ":")
    print("Point:            " + fmt(p))
    var n = find_nearest(k, kd, p)
    print("Nearest neighbor: " + fmt(n.nearest))
    print("Distance:         " + f6(sqrt(n.dist_sqd)))
    print("Nodes visited:    " + String(n.nodes_visited))
    print()


# (globals are not supported in Mojo, so the state lives in a struct)
# minstd generator (state * 48271 mod 2147483647, start 1) so every language gets the same points.
struct Rng:
    var state: Int

    def __init__(out self):
        self.state = 1

    def value(mut self) -> Float64:
        self.state = self.state * 48271 % 2147483647
        return Float64(self.state) / 2147483647.0

    def point(mut self, k: Int) -> List[Float64]:
        var p = List[Float64]()
        for _ in range(k):
            p.append(self.value())
        return p^

    def points(mut self, k: Int, n: Int) -> List[List[Float64]]:
        var ps = List[List[Float64]]()
        for _ in range(n):
            ps.append(self.point(k))
        return ps^


def P(*coords: Float64) -> List[Float64]:
    var r = List[Float64]()
    for c in coords:
        r.append(c)
    return r^


def main():
    var pts1 = List[List[Float64]]()
    pts1.append(P(2, 3))
    pts1.append(P(5, 4))
    pts1.append(P(9, 6))
    pts1.append(P(4, 7))
    pts1.append(P(8, 1))
    pts1.append(P(7, 2))
    var kd1 = KdTree(pts1^, P(0, 0), P(10, 10))
    show_nearest(2, "Wikipedia example data", kd1, P(9.0, 2.0))

    var rng = Rng()
    var N = 1000
    var kd2 = KdTree(rng.points(3, N), P(0, 0, 0), P(1, 1, 1))
    show_nearest(2, "k-d tree with " + String(N) + " random 3D points", kd2, rng.point(3))
