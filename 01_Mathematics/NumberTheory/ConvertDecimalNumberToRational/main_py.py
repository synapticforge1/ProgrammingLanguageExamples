# Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D5): the tolerance is 0 (was 1.0E-6), so the loop stops only at the exact fraction (4527027/5000000, 259259/500000, 3/4, the task's acceptable output) and not at an approximation such as 37031/71417; Rosetta Code behaviour is the standard.
from decimal import Decimal, getcontext

def main():
    floats = [Decimal('0.9054054'), Decimal('0.518518'), Decimal('0.75')]
    for d in floats:
        fraction = to_fraction(d)
        print(f"{d} {fraction}")

    strings = "0.9054054 0.518518 0.75".split()
    for s in strings:
        fraction = to_fraction(Decimal(s))
        print(f"{s} {fraction}")

def to_fraction(x):
    if x < 0:
        return "-" + to_fraction(-x)
    
    tolerance = Decimal('0')
    h1 = Decimal('1')
    h2 = Decimal('0')
    k1 = Decimal('0')
    k2 = Decimal('1')
    b = x
    
    while True:
        a = b.to_integral_exact(rounding='ROUND_FLOOR')
        aux = h1
        h1 = a * h1 + h2
        h2 = aux
        aux = k1
        k1 = a * k1 + k2
        k2 = aux
        b = Decimal('1') / (b - a)
        if abs(x - h1 / k1) <= x * tolerance:
            break

    return f"{int(h1)}/{int(k1)}"

if __name__ == "__main__":
    getcontext().prec = 28  # Set precision to match Java's BigDecimal default
    main()

