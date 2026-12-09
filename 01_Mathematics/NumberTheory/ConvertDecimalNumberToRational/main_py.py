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
    
    tolerance = Decimal('1.0E-6')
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

