# Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Vector2:
    def __init__(self, x, y):
        self.x = x
        self.y = y


class Projection:
    def __init__(self, min_val, max_val):
        self.min = min_val
        self.max = max_val


class Rectangle:
    def __init__(self, x, y, w, h):
        self.x = x
        self.y = y
        self.w = w
        self.h = h


def dot(v1: Vector2, v2: Vector2) -> float:
    return v1.x * v2.x + v1.y * v2.y


def get_axes(poly, axes):
    for i in range(len(poly)):
        vector1 = Vector2(poly[i][0], poly[i][1])
        j = 0 if (i + 1 == len(poly)) else i + 1
        vector2 = Vector2(poly[j][0], poly[j][1])
        edge = Vector2(vector1.x - vector2.x, vector1.y - vector2.y)
        axes[i] = Vector2(-edge.y, edge.x)


def project_onto_axis(poly, axis: Vector2) -> Projection:
    vector0 = Vector2(poly[0][0], poly[0][1])
    min_val = dot(axis, vector0)
    max_val = min_val
    for i in range(1, len(poly)):
        vector = Vector2(poly[i][0], poly[i][1])
        p = dot(axis, vector)
        if p < min_val:
            min_val = p
        elif p > max_val:
            max_val = p
    return Projection(min_val, max_val)


def projections_overlap(proj1: Projection, proj2: Projection) -> bool:
    return not (proj1.max < proj2.min or proj2.max < proj1.min)


def rect_to_polygon(r: Rectangle):
    """Return a new list of 4 vertices representing the rectangle as a polygon."""
    return [
        [r.x, r.y],
        [r.x, r.y + r.h],
        [r.x + r.w, r.y + r.h],
        [r.x + r.w, r.y]
    ]


def polygon_overlaps_rect(poly1, rect: Rectangle) -> bool:
    axes1 = [None] * len(poly1)
    axes2 = [None] * 4
    poly2 = rect_to_polygon(rect)
    get_axes(poly1, axes1)
    get_axes(poly2, axes2)

    for axis in axes1:
        if axis is not None:
            proj1 = project_onto_axis(poly1, axis)
            proj2 = project_onto_axis(poly2, axis)
            if not projections_overlap(proj1, proj2):
                return False

    for axis in axes2:
        if axis is not None:
            proj1 = project_onto_axis(poly1, axis)
            proj2 = project_onto_axis(poly2, axis)
            if not projections_overlap(proj1, proj2):
                return False

    return True


def Poly(poly):
    """Return a string representation of the polygon, e.g. '{ {0, 0}, {0, 2}, ... }'"""
    parts = []
    for vertex in poly:
        parts.append(f"{{{vertex[0]}, {vertex[1]}}}")
    return "{ " + ", ".join(parts) + " }"


if __name__ == "__main__":
    poly = [[0, 0], [0, 2], [1, 4], [2, 2], [2, 0]]

    rect1 = Rectangle(4, 0, 2, 2)
    poly_rect1 = rect_to_polygon(rect1)

    rect2 = Rectangle(1, 0, 8, 2)
    poly_rect2 = rect_to_polygon(rect2)

    print(f"poly = {Poly(poly)},   rect1 = {Poly(poly_rect1)}   =>   "
          f"poly and rect1 overlap? {polygon_overlaps_rect(poly, rect1)}")

    print(f"poly = {Poly(poly)},   rect2 = {Poly(poly_rect2)}   =>   "
          f"poly and rect2 overlap? {polygon_overlaps_rect(poly, rect2)}")
