class Vector2:
    def __init__(self, x, y):
        self.x = x
        self.y = y

class Projection:
    def __init__(self, min, max):
        self.min = min
        self.max = max

class Rectangle:
    def __init__(self, x, y, w, h):
        self.x = x
        self.y = y
        self.w = w
        self.h = h

def dot(v1, v2):
    return v1.x * v2.x + v1.y * v2.y

def get_axes(poly, axes):
    for i in range(len(poly)):
        vector1 = Vector2(poly[i][0], poly[i][1])
        j = 0 if (i + 1 == len(poly)) else i + 1
        vector2 = Vector2(poly[j][0], poly[j][1])
        edge = Vector2(vector1.x - vector2.x, vector1.y - vector2.y)
        axes[i] = Vector2(-edge.y, edge.x)

def project_onto_axis(poly, axis):
    vector0 = Vector2(poly[0][0], poly[0][1])
    min = dot(axis, vector0)
    max = min
    for i in range(1, len(poly)):
        vector = Vector2(poly[i][0], poly[i][1])
        p = dot(axis, vector)
        if p < min:
            min = p
        elif p > max:
            max = p
    return Projection(min, max)

def projections_overlap(proj1, proj2):
    return not (proj1.max < proj2.min or proj2.max < proj1.min)

def rect_to_polygon(r):
    return [
        [r.x, r.y],
        [r.x, r.y + r.h],
        [r.x + r.w, r.y + r.h],
        [r.x + r.w, r.y]
    ]

def polygon_overlaps_rect(poly1, rect):
    axes1 = [None] * len(poly1)
    axes2 = [None] * 4
    poly2 = rect_to_polygon(rect)
    get_axes(poly1, axes1)
    get_axes(poly2, axes2)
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

def print_poly(poly):
    print("{ ", end="")
    for i, vertex in enumerate(poly):
        print("{}, ".format(vertex) if i < len(poly) - 1 else "{}".format(vertex), end="")
    print(" }")

if __name__ == "__main__":
    poly = [[0, 0], [0, 2], [1, 4], [2, 2], [2, 0]]
    rect1 = Rectangle(4, 0, 2, 2)
    rect2 = Rectangle(1, 0, 8, 2)
    print("poly  = ", end="")
    print_poly(poly)
    print("rect1 = {{{}, {}, {}, {}}} => ".format(rect1.x, rect1.y, rect1.w, rect1.h), end="")
    poly2 = rect_to_polygon(rect1)
    print_poly(poly2)
    print("rect2 = {{{}, {}, {}, {}}} => ".format(rect2.x, rect2.y, rect2.w, rect2.h), end="")
    poly2 = rect_to_polygon(rect2)
    print_poly(poly2)
    print()
    print("poly and rect1 overlap? {}".format(polygon_overlaps_rect(poly, rect1)))
    print("poly and rect2 overlap? {}".format(polygon_overlaps_rect(poly, rect2)))