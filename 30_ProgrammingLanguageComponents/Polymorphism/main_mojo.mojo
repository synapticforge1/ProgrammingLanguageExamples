# Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo structs have no inheritance, so a trait (Describable) gives the polymorphic describe(), and Circle holds a
# Point instead of extending it. Mojo has no "%f" format spec, so fixed6() writes six decimals by hand.


def fixed6(x: Float64) -> String:
    var micro = Int(round(x * 1000000.0))
    var whole = micro // 1000000
    var frac = String(micro % 1000000)
    while frac.byte_length() < 6:
        frac = "0" + frac
    return String(whole) + "." + frac


trait Describable:
    def describe(self) -> String:
        ...


struct Point(Describable, Copyable):
    var x: Float64
    var y: Float64

    def __init__(out self, x: Float64 = 0.0, y: Float64 = 0.0):
        self.x = x
        self.y = y

    def describe(self) -> String:
        return "<Point x: " + fixed6(self.x) + " y: " + fixed6(self.y) + ">"


struct Circle(Describable, Copyable):
    var center: Point
    var radius: Float64

    def __init__(out self, x: Float64 = 0.0, y: Float64 = 0.0, radius: Float64 = 1.0):
        self.center = Point(x, y)
        self.radius = radius

    def describe(self) -> String:
        return (
            "<Circle x: " + fixed6(self.center.x) + " y: " + fixed6(self.center.y)
            + " radius: " + fixed6(self.radius) + ">"
        )


def show[T: Describable](v: T):
    print(v.describe())


def main():
    show(Point())
    show(Point(3, 4))
    show(Point(y=4))
    show(Point(x=3))
    show(Circle())
    show(Circle(3, 4))
    show(Circle(3, 4, 7))
    show(Circle(radius=10))
    show(Circle(x=127))
    var p = Point(1.25, 3.87)
    show(p)
    p.x = 10.81
    show(p)
    var c = Circle(p.x, p.y, 21.4)
    show(c)
    c.center.x = 1.0
    show(c)
