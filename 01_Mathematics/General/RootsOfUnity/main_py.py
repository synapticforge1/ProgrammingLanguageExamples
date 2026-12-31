# Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D74): each value is rounded to 14 significant digits (fmt), because the last digits depend on the platform's math library.
import math

def fmt(x):
    return repr(float(f"{x:.14g}"))

class Complex:
    def __init__(self, r, i):
        self.r = r
        self.i = i

    def __str__(self):
        if self.i == 0.0:
            return fmt(self.r)
        elif self.r == 0.0:
            return f"{fmt(self.i)}i"
        else:
            return f"{fmt(self.r)} + {fmt(self.i)}i"

    def __repr__(self):
        return self.__str__()

def unity_roots(n):
    result = []
    for k in range(1, int(n)):
        a = k * 2 * math.pi / float(n)
        r = math.cos(a)
        i = math.sin(a)
        if abs(r) < 1e-6:
            r = 0.0
        if abs(i) < 1e-6:
            i = 0.0
        result.append(Complex(r, i))
    return result

if __name__ == "__main__":
    for i in range(1, 5):
        print([1] + unity_roots(i))
    print([1] + unity_roots(5.0))
