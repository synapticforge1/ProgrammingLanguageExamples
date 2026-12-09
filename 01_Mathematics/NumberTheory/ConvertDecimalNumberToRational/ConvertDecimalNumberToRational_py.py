from fractions import Fraction
for d in (0.9054054, 0.518518, 0.75): print(d, Fraction.from_float(d).limit_denominator(100))
for d in '0.9054054 0.518518 0.75'.split(): print(d, Fraction(d))