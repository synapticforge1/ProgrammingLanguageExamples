# Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from typing import List, Tuple, Sequence, cast

Vector2 = Tuple[float, float]
Projection = Tuple[float, float]
Polygon = Sequence[Sequence[float]]

def dot(v1: Vector2, v2: Vector2) -> float:
    return v1[0] * v2[0] + v1[1] * v2[1]

def get_axes(poly: Polygon) -> List[Vector2]:
    axes = []
    for i in range(len(poly)):
        v1 = poly[i]
        j = 0 if i + 1 == len(poly) else i + 1
        v2 = poly[j]
        edge = (v1[0] - v2[0], v1[1] - v2[1])
        axes.append((-edge[1], edge[0]))
    return axes

def project_onto_axis(poly: Polygon, axis: Vector2) -> Projection:
    first = cast(Vector2, poly[0])
    min_proj = max_proj = dot(axis, first)
    for i in range(1, len(poly)):
        p = dot(axis, cast(Vector2, poly[i]))
        if p < min_proj:
            min_proj = p
        elif p > max_proj:
            max_proj = p
    return (min_proj, max_proj)

def projections_overlap(proj1: Projection, proj2: Projection) -> bool:
    if proj1[1] < proj2[0] or proj2[1] < proj1[0]:
        return False
    return True

def polygons_overlap(poly1: Polygon, poly2: Polygon) -> bool:
    axes1 = get_axes(poly1)
    axes2 = get_axes(poly2)
    for axis in axes1 + axes2:
        proj1 = project_onto_axis(poly1, axis)
        proj2 = project_onto_axis(poly2, axis)
        if not projections_overlap(proj1, proj2):
            return False
    return True

def poly_str(poly: Polygon) -> str:
    return "{" + ", ".join(f"{{{p[0]}, {p[1]}}}" for p in poly) + "}"

if __name__ == "__main__":
    poly1 = [[0, 0], [0, 2], [1, 4], [2, 2], [2, 0]]
    poly2 = [[4, 0], [4, 2], [5, 4], [6, 2], [6, 0]]
    poly3 = [[1, 0], [1, 2], [5, 4], [9, 2], [9, 0]]

    print(f"poly1 = {poly_str(poly1)}, \npoly2 = {poly_str(poly2)} \n=> poly1 and poly2 overlap? {polygons_overlap(poly1, poly2)}\n")
    print(f"poly1 = {poly_str(poly1)}, \npoly3 = {poly_str(poly3)} \n=> poly1 and poly3 overlap? {polygons_overlap(poly1, poly3)}\n")
    print(f"poly2 = {poly_str(poly2)}, \npoly3 = {poly_str(poly3)} \n=> poly2 and poly3 overlap? {polygons_overlap(poly2, poly3)}\n")
