# Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# A polygon is a flat List[Float64] of x, y pairs.


def get_axes(poly: List[Float64]) -> List[Float64]:
    var n = len(poly) // 2
    var axes = List[Float64]()
    for i in range(n):
        var j = 0 if i + 1 == n else i + 1
        var ex = poly[2 * i] - poly[2 * j]
        var ey = poly[2 * i + 1] - poly[2 * j + 1]
        axes.append(-ey)
        axes.append(ex)
    return axes^


def project_min_max(poly: List[Float64], ax: Float64, ay: Float64) -> Tuple[Float64, Float64]:
    var min_proj = ax * poly[0] + ay * poly[1]
    var max_proj = min_proj
    for i in range(1, len(poly) // 2):
        var p = ax * poly[2 * i] + ay * poly[2 * i + 1]
        if p < min_proj:
            min_proj = p
        elif p > max_proj:
            max_proj = p
    return (min_proj, max_proj)


def polygons_overlap(poly1: List[Float64], poly2: List[Float64]) -> Bool:
    var axes = get_axes(poly1)
    axes.extend(get_axes(poly2))
    for k in range(len(axes) // 2):
        var ax = axes[2 * k]
        var ay = axes[2 * k + 1]
        var proj1 = project_min_max(poly1, ax, ay)
        var proj2 = project_min_max(poly2, ax, ay)
        if proj1[1] < proj2[0] or proj2[1] < proj1[0]:
            return False
    return True


def poly_str(poly: List[Float64]) -> String:
    var s = String("{")
    for i in range(len(poly) // 2):
        if i > 0:
            s += ", "
        s += "{" + String(Int(poly[2 * i])) + ", " + String(Int(poly[2 * i + 1])) + "}"
    s += "}"
    return s^


def report(n1: String, p1: List[Float64], n2: String, p2: List[Float64]):
    var r = "True" if polygons_overlap(p1, p2) else "False"
    print(n1 + " = " + poly_str(p1) + ", \n" + n2 + " = " + poly_str(p2) + " \n=> " + n1 + " and " + n2 + " overlap? " + r + "\n")


def main():
    var poly1: List[Float64] = [0, 0, 0, 2, 1, 4, 2, 2, 2, 0]
    var poly2: List[Float64] = [4, 0, 4, 2, 5, 4, 6, 2, 6, 0]
    var poly3: List[Float64] = [1, 0, 1, 2, 5, 4, 9, 2, 9, 0]

    report("poly1", poly1, "poly2", poly2)
    report("poly1", poly1, "poly3", poly3)
    report("poly2", poly2, "poly3", poly3)
