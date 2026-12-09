from typing import List, Tuple

class Vector2:
    def __init__(self, x: float, y: float):
        self.x = x
        self.y = y

class Projection:
    def __init__(self, min: float, max: float):
        self.min = min
        self.max = max

def dot(v1: Vector2, v2: Vector2) -> float:
    return v1.x * v2.x + v1.y * v2.y

def get_axes(poly: List[Tuple[float, float]]) -> List[Vector2]:
    axes = []
    for i in range(len(poly)):
        vector1 = Vector2(*poly[i])
        j = 0 if i + 1 == len(poly) else i + 1
        vector2 = Vector2(*poly[j])
        edge = Vector2(vector1.x - vector2.x, vector1.y - vector2.y)
        axes.append(Vector2(-edge.y, edge.x))
    return axes

def project_onto_axis(poly: List[Tuple[float, float]], axis: Vector2) -> Projection:
    vector0 = Vector2(*poly[0])
    min_projection = dot(axis, vector0)
    max_projection = min_projection
    for i in range(1, len(poly)):
        vector = Vector2(*poly[i])
        p = dot(axis, vector)
        min_projection = min(min_projection, p)
        max_projection = max(max_projection, p)
    return Projection(min_projection, max_projection)

def projections_overlap(proj1: Projection, proj2: Projection) -> bool:
    return not (proj1.max < proj2.min or proj2.max < proj1.min)

def polygons_overlap(poly1: List[Tuple[float, float]], poly2: List[Tuple[float, float]]) -> bool:
    axes1 = get_axes(poly1)
    axes2 = get_axes(poly2)
    for axis in axes1:
        proj1 = project_onto_axis(poly1, axis)
        proj2 = project_onto_axis(poly2, axis)
        if not projections_overlap(proj1, proj2):
            return False
    for axis in axes2:
        proj1 = project_onto_axis(poly1, axis)
        proj2 = project_onto_axis(poly2, axis)
        if not projections_overlap(proj1, proj2):
            return False
    return True

def print_poly(poly: List[Tuple[float, float]]):
    print("{ ", end="")
    for i, (x, y) in enumerate(poly):
        print(f"{{{x}, {y}}}", end="")
        if i < len(poly) - 1:
            print(", ", end="")
    print(" }")

if __name__ == "__main__":
    poly1 = [(0, 0), (0, 2), (1, 4), (2, 2), (2, 0)]
    poly2 = [(4, 0), (4, 2), (5, 4), (6, 2), (6, 0)]
    poly3 = [(1, 0), (1, 2), (5, 4), (9, 2), (9, 0)]
    print("poly1 = ", end="")
    print_poly(poly1)
    print("poly2 = ", end="")
    print_poly(poly2)
    print("poly3 = ", end="")
    print_poly(poly3)
    print()
    print(f"poly1 and poly2 overlap? {'true' if polygons_overlap(poly1, poly2) else 'false'}")
    print(f"poly1 and poly3 overlap? {'true' if polygons_overlap(poly1, poly3) else 'false'}")
    print(f"poly2 and poly3 overlap? {'true' if polygons_overlap(poly2, poly3) else 'false'}")