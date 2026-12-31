# Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from typing import List

class Point:
    def __init__(self, x: int, y: int):
        self.x = x
        self.y = y
    
    def __lt__(self, other):
        return self.x < other.x
    
    def __str__(self):
        return f"({self.x}, {self.y})"
    
    def __repr__(self):
        return str(self)

def convex_hull(p: List[Point]) -> List[Point]:
    if not p:
        return []
    
    p.sort()
    h = []

    # lower hull
    for pt in p:
        while len(h) >= 2 and not ccw(h[-2], h[-1], pt):
            h.pop()
        h.append(pt)

    # upper hull
    t = len(h) + 1
    for i in range(len(p) - 2, -1, -1):
        pt = p[i]
        while len(h) >= t and not ccw(h[-2], h[-1], pt):
            h.pop()
        h.append(pt)

    h.pop()
    return h

def ccw(a: Point, b: Point, c: Point) -> bool:
    """Returns true if the three points make a counter-clockwise turn"""
    return ((b.x - a.x) * (c.y - a.y)) > ((b.y - a.y) * (c.x - a.x))

if __name__ == "__main__":
    points = [
        Point(16,  3), Point(12, 17), Point( 0,  6), Point(-4, -6), Point(16,  6),
        Point(16, -7), Point(16, -3), Point(17, -4), Point( 5, 19), Point(19, -8),
        Point( 3, 16), Point(12, 13), Point( 3, -4), Point(17,  5), Point(-3, 15),
        Point(-3, -9), Point( 0, 11), Point(-9, -3), Point(-4, -2), Point(12, 10)
    ]
    
    hull = convex_hull(points)
    print(f"Convex Hull: {hull}")