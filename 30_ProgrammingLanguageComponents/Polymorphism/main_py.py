# Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: the printed text no longer holds the object's memory address (id), which differs on every run, so the output is deterministic.
class Point(object):
    def __init__(self, x=0.0, y=0.0):
        self.x = x
        self.y = y
    def __repr__(self):
        return '<Point x: %f y: %f>' % (self.x, self.y)

class Circle(Point):
    def __init__(self, x=0.0, y=0.0, radius=1.0):
        Point.__init__(self, x, y)
        self.radius = radius
    def __repr__(self):
        return '<Circle x: %f y: %f radius: %f>' % (
            self.x, self.y, self.radius)

p1 = Point()
print(Point())
print(Point(3, 4))
print(Point(y=4))
print(Point(x=3))
print(Circle())
print(Circle(3, 4))
print(Circle(3, 4, 7))
print(Circle(radius=10))
print(Circle(x=127))
p = Point(1.25, 3.87)
print(p)
p.x = 10.81
print(p)
c = Circle(p.x, p.y, 21.4)
print(c)
c.x = 1.0
print(c)
