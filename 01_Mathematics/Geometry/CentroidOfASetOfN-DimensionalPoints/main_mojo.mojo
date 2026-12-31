# Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def centroid(pts: List[List[Float64]]) -> List[Float64]:
    var n = len(pts)
    var d = len(pts[0])
    var ctr: List[Float64] = []
    for j in range(d):
        var s = 0.0
        for i in range(n):
            s += pts[i][j]
        ctr.append(s / Float64(n))
    return ctr^


# String(Float64) is the shortest round-trip form with ".0" on a whole number, like Python's repr
def braces(v: List[Float64]) -> String:
    var parts: List[String] = []
    for x in v:
        parts.append(String(x))
    return "{" + ", ".join(parts) + "}"


def main():
    var sets: List[List[List[Float64]]] = [
        [[1.0], [2.0], [3.0]],
        [[8.0, 2.0], [0.0, 0.0]],
        [[5.0, 5.0, 0.0], [10.0, 10.0, 0.0]],
        [[1.0, 3.1, 6.5], [-2.0, -5.0, 3.4], [-7.0, -4.0, 9.0], [2.0, 0.0, 3.0]],
        [[0.0, 0.0, 0.0, 0.0, 1.0], [0.0, 0.0, 0.0, 1.0, 0.0], [0.0, 0.0, 1.0, 0.0, 0.0], [0.0, 1.0, 0.0, 0.0, 0.0]],
    ]
    for pts in sets:
        var ps: List[String] = []
        for p in pts:
            ps.append(braces(p))
        print("{" + ", ".join(ps) + "} => Centroid: " + braces(centroid(pts)))
