# Rosetta Code: Find the intersection of two lines - https://rosettacode.org/wiki/Find_the_intersection_of_two_lines
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def line_intersect(
    ax1: Float64, ay1: Float64, ax2: Float64, ay2: Float64,
    bx1: Float64, by1: Float64, bx2: Float64, by2: Float64,
) -> Optional[Tuple[Float64, Float64]]:
    var d = (by2 - by1) * (ax2 - ax1) - (bx2 - bx1) * (ay2 - ay1)
    if d == 0.0:
        return None
    var ua = ((bx2 - bx1) * (ay1 - by1) - (by2 - by1) * (ax1 - bx1)) / d
    var ub = ((ax2 - ax1) * (ay1 - by1) - (ay2 - ay1) * (ax1 - bx1)) / d
    if not (0.0 <= ua and ua <= 1.0 and 0.0 <= ub and ub <= 1.0):
        return None
    return (ax1 + ua * (ax2 - ax1), ay1 + ua * (ay2 - ay1))


def main():
    var pt = line_intersect(4.0, 0.0, 6.0, 10.0, 0.0, 3.0, 10.0, 7.0)
    if pt:
        # String(Float64) is the shortest form with ".0" on a whole number, like Python's repr
        print("(" + String(pt.value()[0]) + ", " + String(pt.value()[1]) + ")")
    else:
        print("None")
