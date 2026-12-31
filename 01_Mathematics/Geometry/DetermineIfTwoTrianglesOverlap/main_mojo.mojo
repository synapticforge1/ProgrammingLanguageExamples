# Rosetta Code: Determine if two triangles overlap - https://rosettacode.org/wiki/Determine_if_two_triangles_overlap
# Transliterated from main_py.py (Rosetta Code has no Mojo solution), with the determinant written out as the 2D formula of the RC C solution (the same value as numpy's 3x3 one for these inputs). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# A triangle is a List of six numbers: x1, y1, x2, y2, x3, y3. The eight cases are those of main_py.py; each prints the result, then the expected result.


def det2d(t: List[Float64]) -> Float64:
    return t[0] * (t[3] - t[5]) + t[2] * (t[5] - t[1]) + t[4] * (t[1] - t[3])


# Triangles must be expressed anti-clockwise: swap the 2nd and 3rd points when allowed (else the empty list means failure)
def check_winding(t: List[Float64], allow_reversed: Bool) -> List[Float64]:
    if det2d(t) < 0.0:
        if allow_reversed:
            var r: List[Float64] = [t[0], t[1], t[4], t[5], t[2], t[3]]
            return r^
        var empty: List[Float64] = []
        return empty^
    return t.copy()


# Points on the boundary are considered as colliding when on_boundary, else they are not
def chk_edge(t: List[Float64], eps: Float64, on_boundary: Bool) -> Bool:
    if on_boundary:
        return det2d(t) < eps
    return det2d(t) <= eps


# do all of b's points lie on the external side of some edge of a?
def separated(a: List[Float64], b: List[Float64], eps: Float64, on_boundary: Bool) -> Bool:
    for i in range(3):
        var j = (i + 1) % 3
        var all = True
        for k in range(3):
            var e: List[Float64] = [a[2 * i], a[2 * i + 1], a[2 * j], a[2 * j + 1], b[2 * k], b[2 * k + 1]]
            if not chk_edge(e, eps, on_boundary):
                all = False
        if all:
            return True
    return False


def tri_tri_2d(a1: List[Float64], a2: List[Float64], allow_reversed: Bool, on_boundary: Bool) -> Bool:
    var eps = 0.0
    var t1 = check_winding(a1, allow_reversed)
    var t2 = check_winding(a2, allow_reversed)
    if len(t1) == 0 or len(t2) == 0:
        return False
    # For each edge E of one triangle, if all points of the other lie on the external side of E the triangles do not collide.
    if separated(t1, t2, eps, on_boundary) or separated(t2, t1, eps, on_boundary):
        return False
    return True


def show(got: Bool, expected: Bool):
    var g = "True" if got else "False"
    var e = "True" if expected else "False"
    print(g, e)


def main():
    show(tri_tri_2d([0, 0, 5, 0, 0, 5], [0, 0, 5, 0, 0, 6], False, True), True)
    show(tri_tri_2d([0, 0, 0, 5, 5, 0], [0, 0, 0, 6, 5, 0], True, True), True)
    show(tri_tri_2d([0, 0, 5, 0, 0, 5], [-10, 0, -5, 0, -1, 6], False, True), False)
    show(tri_tri_2d([0, 0, 5, 0, 2.5, 5], [0, 4, 2.5, -1, 5, 4], False, True), True)
    show(tri_tri_2d([0, 0, 1, 1, 0, 2], [2, 1, 3, 0, 3, 2], False, True), False)
    show(tri_tri_2d([0, 0, 1, 1, 0, 2], [2, 1, 3, -2, 3, 4], False, True), False)
    # Barely touching
    show(tri_tri_2d([0, 0, 1, 0, 0, 1], [1, 0, 2, 0, 1, 1], False, True), True)
    show(tri_tri_2d([0, 0, 1, 0, 0, 1], [1, 0, 2, 0, 1, 1], False, False), False)
