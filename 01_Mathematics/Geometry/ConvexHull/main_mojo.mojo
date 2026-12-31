# Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


@fieldwise_init
struct Point(Copyable, Movable):
    var x: Int
    var y: Int

    def __str__(self) -> String:
        return "(" + String(self.x) + ", " + String(self.y) + ")"


# true if the three points make a counter-clockwise turn
def ccw(a: Point, b: Point, c: Point) -> Bool:
    return ((b.x - a.x) * (c.y - a.y)) > ((b.y - a.y) * (c.x - a.x))


def convex_hull(pts: List[Point]) -> List[Point]:
    var h = List[Point]()
    if len(pts) == 0:
        return h^
    # stable insertion sort by x only, as main_py.py's list.sort does
    var p = List[Point]()
    for q in pts:
        var i = len(p)
        while i > 0 and p[i - 1].x > q.x:
            i -= 1
        p.insert(i, q.copy())

    # lower hull
    for k in range(len(p)):
        while len(h) >= 2 and not ccw(h[len(h) - 2], h[len(h) - 1], p[k]):
            _ = h.pop()
        h.append(p[k].copy())

    # upper hull
    var t = len(h) + 1
    for k in range(len(p) - 2, -1, -1):
        while len(h) >= t and not ccw(h[len(h) - 2], h[len(h) - 1], p[k]):
            _ = h.pop()
        h.append(p[k].copy())

    _ = h.pop()
    return h^


def main():
    var xs: List[Int] = [16, 12, 0, -4, 16, 16, 16, 17, 5, 19, 3, 12, 3, 17, -3, -3, 0, -9, -4, 12]
    var ys: List[Int] = [3, 17, 6, -6, 6, -7, -3, -4, 19, -8, 16, 13, -4, 5, 15, -9, 11, -3, -2, 10]
    var points = List[Point]()
    for i in range(len(xs)):
        points.append(Point(xs[i], ys[i]))
    var hull = convex_hull(points)
    var parts = List[String]()
    for q in hull:
        parts.append(q.__str__())
    print("Convex Hull: [" + ", ".join(parts) + "]")
