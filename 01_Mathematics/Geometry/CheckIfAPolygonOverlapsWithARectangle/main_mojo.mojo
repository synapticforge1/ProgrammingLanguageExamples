# Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


struct Vector2(Copyable, Movable):
    var x: Float64
    var y: Float64

    def __init__(out self, x: Float64, y: Float64):
        self.x = x
        self.y = y


struct Projection(Copyable, Movable):
    var lo: Float64
    var hi: Float64

    def __init__(out self, lo: Float64, hi: Float64):
        self.lo = lo
        self.hi = hi


struct Rectangle(Copyable, Movable):
    var x: Float64
    var y: Float64
    var w: Float64
    var h: Float64

    def __init__(out self, x: Float64, y: Float64, w: Float64, h: Float64):
        self.x = x
        self.y = y
        self.w = w
        self.h = h


def dot(v1: Vector2, v2: Vector2) -> Float64:
    return v1.x * v2.x + v1.y * v2.y


def get_axes(poly: List[List[Float64]]) -> List[Vector2]:
    var axes = List[Vector2]()
    for i in range(len(poly)):
        var vector1 = Vector2(poly[i][0], poly[i][1])
        var j = 0 if i + 1 == len(poly) else i + 1
        var vector2 = Vector2(poly[j][0], poly[j][1])
        var edge = Vector2(vector1.x - vector2.x, vector1.y - vector2.y)
        axes.append(Vector2(-edge.y, edge.x))
    return axes^


def project_onto_axis(poly: List[List[Float64]], axis: Vector2) -> Projection:
    var lo = dot(axis, Vector2(poly[0][0], poly[0][1]))
    var hi = lo
    for i in range(1, len(poly)):
        var p = dot(axis, Vector2(poly[i][0], poly[i][1]))
        if p < lo:
            lo = p
        elif p > hi:
            hi = p
    return Projection(lo, hi)


def projections_overlap(proj1: Projection, proj2: Projection) -> Bool:
    return not (proj1.hi < proj2.lo or proj2.hi < proj1.lo)


def rect_to_polygon(r: Rectangle) -> List[List[Float64]]:
    var poly: List[List[Float64]] = [
        [r.x, r.y],
        [r.x, r.y + r.h],
        [r.x + r.w, r.y + r.h],
        [r.x + r.w, r.y],
    ]
    return poly^


def axes_overlap(
    poly1: List[List[Float64]], poly2: List[List[Float64]], axes: List[Vector2]
) -> Bool:
    for axis in axes:
        if not projections_overlap(
            project_onto_axis(poly1, axis), project_onto_axis(poly2, axis)
        ):
            return False
    return True


def polygon_overlaps_rect(poly1: List[List[Float64]], rect: Rectangle) -> Bool:
    var poly2 = rect_to_polygon(rect)
    return axes_overlap(poly1, poly2, get_axes(poly1)) and axes_overlap(
        poly1, poly2, get_axes(poly2)
    )


# all coordinates here are whole numbers, printed as integers
def poly_string(poly: List[List[Float64]]) -> String:
    var s = String("{ ")
    for i in range(len(poly)):
        if i > 0:
            s += ", "
        s += "{" + String(Int(poly[i][0])) + ", " + String(Int(poly[i][1])) + "}"
    s += " }"
    return s^


def py_bool(b: Bool) -> String:
    return "True" if b else "False"


def main():
    var poly: List[List[Float64]] = [[0, 0], [0, 2], [1, 4], [2, 2], [2, 0]]
    var rect1 = Rectangle(4, 0, 2, 2)
    var rect2 = Rectangle(1, 0, 8, 2)
    print(
        "poly = " + poly_string(poly) + ",   rect1 = " + poly_string(rect_to_polygon(rect1))
        + "   =>   poly and rect1 overlap? " + py_bool(polygon_overlaps_rect(poly, rect1))
    )
    print(
        "poly = " + poly_string(poly) + ",   rect2 = " + poly_string(rect_to_polygon(rect2))
        + "   =>   poly and rect2 overlap? " + py_bool(polygon_overlaps_rect(poly, rect2))
    )
