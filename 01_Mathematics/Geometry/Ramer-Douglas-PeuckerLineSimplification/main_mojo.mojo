# Rosetta Code: Ramer-Douglas-Peucker line simplification - https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.math import sqrt


# Whole numbers print without ".0", like main_py.py's json.dumps; String(Float64) gives -0.1 for the rest.
def fmt(v: Float64) -> String:
    if Float64(Int(v)) == v:
        return String(Int(v))
    return String(v)


def perpendicular_distance(point: List[Float64], start: List[Float64], end: List[Float64]) -> Float64:
    var dx = end[0] - start[0]
    var dy = end[1] - start[1]
    var mag = sqrt(dx * dx + dy * dy)
    if mag > 0:
        var num = (point[1] - start[1]) * dx - (point[0] - start[0]) * dy
        if num < 0:
            num = -num
        return num / mag
    return 0.0


# Returns the indices of the points kept between start and end.
def simplify_dp(coords: List[List[Float64]], start: Int, end: Int, tolerance: Float64) -> List[Int]:
    var max_distance = 0.0
    var index = 0
    for i in range(start + 1, end):
        var distance = perpendicular_distance(coords[i], coords[start], coords[end])
        if distance > max_distance:
            max_distance = distance
            index = i
    if max_distance > tolerance:
        var results1 = simplify_dp(coords, start, index, tolerance)
        var results2 = simplify_dp(coords, index, end, tolerance)
        # combine, removing the duplicate middle point
        var result: List[Int] = []
        for k in range(len(results1) - 1):
            result.append(results1[k])
        for k in range(len(results2)):
            result.append(results2[k])
        return result^
    var pair: List[Int] = [start, end]
    return pair^


def main():
    var coords: List[List[Float64]] = [
        [0.0, 0.0], [1.0, 0.1], [2.0, -0.1], [3.0, 5.0], [4.0, 6.0],
        [5.0, 7.0], [6.0, 8.1], [7.0, 9.0], [8.0, 9.0], [9.0, 9.0],
    ]
    var kept = simplify_dp(coords, 0, len(coords) - 1, 1.0)
    var parts: List[String] = []
    for k in range(len(kept)):
        var p = coords[kept[k]].copy()
        parts.append("[" + fmt(p[0]) + ", " + fmt(p[1]) + "]")
    print("LineString [" + ", ".join(parts) + "]")
