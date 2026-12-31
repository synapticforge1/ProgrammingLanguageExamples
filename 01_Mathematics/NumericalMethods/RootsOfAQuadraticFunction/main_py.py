# Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D74): each number prints rounded to 14 significant digits (num), because the last digits depend on which form of the formula a language uses.
import math

def num(x):
    return str(float(f"{x:.14g}")) if isinstance(x, float) else str(x)

class Complex:
    def __init__(self, r, i):
        self.r = r
        self.i = i

    def __str__(self):
        if self.i == 0.0:
            return num(self.r)
        elif self.r == 0.0:
            return f"{num(self.i)}i"
        else:
            return f"{num(self.r)} + {num(self.i)}i"

class Solution:
    def __init__(self, x1, x2):
        self.x1 = x1
        self.x2 = x2

    def __str__(self):
        if self.x1 == self.x2:
            return f"X1,2 = {num(self.x1)}"
        else:
            return f"X1 = {num(self.x1)}, X2 = {num(self.x2)}"

class Equation:
    def __init__(self, a, b, c):
        self.a = a
        self.b = b
        self.c = c
        self._quadratic_roots = None

    def __str__(self):
        return f"Equation({num(self.a)}, {num(self.b)}, {num(self.c)})"

    @property
    def quadratic_roots(self):
        if self._quadratic_roots is None:
            _2a = self.a + self.a
            d = self.b * self.b - 4.0 * self.a * self.c  # discriminant
            if d < 0.0:
                r = -self.b / _2a
                i = math.sqrt(-d) / _2a
                self._quadratic_roots = Solution(Complex(r, i), Complex(r, -i))
            else:
                # avoid calculating -b +/- sqrt(d), to avoid any
                # subtractive cancellation when it is near zero.
                r = (-self.b + math.sqrt(d)) / _2a if self.b < 0.0 else (-self.b - math.sqrt(d)) / _2a
                self._quadratic_roots = Solution(r, self.c / (self.a * r))
        return self._quadratic_roots

if __name__ == "__main__":
    equations = [
        Equation(1.0, 22.0, -1323.0),   # two distinct real roots
        Equation(6.0, -23.0, 20.0),     # with a != 1.0
        Equation(1.0, -1.0e9, 1.0),     # with one root near zero
        Equation(1.0, 2.0, 1.0),        # one real root (double root)
        Equation(1.0, 0.0, 1.0),        # two imaginary roots
        Equation(1.0, 1.0, 1.0)         # two complex roots
    ]

    for eq in equations:
        print(f"{eq}\n{eq.quadratic_roots}")