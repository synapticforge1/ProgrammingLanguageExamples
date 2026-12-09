class Point(object):
    def __init__(self, x=0.0, y=0.0):
        self.x = x
        self.y = y
    def __repr__(self):
        return '<Point 0x%x x: %f y: %f>' % (id(self), self.x, self.y)

class Circle(Point):
    def __init__(self, x=0.0, y=0.0, radius=1.0):
        Point.__init__(self, x, y)
        self.radius = radius
    def __repr__(self):
        return '<Circle 0x%x x: %f y: %f radius: %f>' % (
            id(self), self.x, self.y, self.radius)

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