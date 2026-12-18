# Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo 1.2 has no inheritance and no run-time trait objects, so S1, S2 and T are separate structs that
# implement one trait (Speaker); generic functions over the trait give the polymorphism at compile time. A Python
# variable that is rebound to an object of another class (u = b) becomes a new variable here, and "u references b"
# is an ArcPointer shared with b.
from std.memory import ArcPointer


trait Speaker(Copyable):
    def speak(self): ...
    def set_value(mut self, v: String): ...


struct T(Speaker):
    var my_value: String

    def __init__(out self):
        self.my_value = "I'm a T."

    def speak(self):
        print("T Hello", self.my_value)

    def set_value(mut self, v: String):
        self.my_value = v

    def clone(self) -> Self:
        return self.copy()


struct S1(Speaker):
    var my_value: String

    def __init__(out self):
        self.my_value = "I'm a T."

    def speak(self):
        print("S1 Meow", self.my_value)

    def set_value(mut self, v: String):
        self.my_value = v

    def clone(self) -> Self:
        return self.copy()


struct S2(Speaker):
    var my_value: String

    def __init__(out self):
        self.my_value = "I'm a T."

    def speak(self):
        print("S2 Woof", self.my_value)

    def set_value(mut self, v: String):
        self.my_value = v

    def clone(self) -> Self:
        return self.copy()


def make[X: Speaker](mut x: X, color: String):
    x.set_value(color)
    x.speak()


def main():
    print("creating initial objects of types S1, S2, and T")
    var a = S1()
    make(a, "Green")
    var b = S2()
    make(b, "Blue")
    var u0 = T()
    make(u0, "Purple")

    print("Making copy of a as u, colors and types should match")
    var u = a.clone()
    u.speak()
    a.speak()
    print("Assigning new color to u, A's color should be unchanged.")
    u.set_value("Orange")
    u.speak()
    a.speak()

    print("Assigning u to reference same object as b, colors and types should match")
    var b_ref = ArcPointer(b^)
    var shared = b_ref.copy()
    shared[].speak()
    b_ref[].speak()
    print("Assigning new color to u. Since u,b references same object b's color changes as well")
    shared[].set_value("Yellow")
    shared[].speak()
    b_ref[].speak()
