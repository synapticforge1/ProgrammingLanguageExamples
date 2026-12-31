# Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from decimal import Decimal, getcontext

getcontext().prec = 55


def sqrt2(n: int):
    return (Decimal(2), Decimal(1)) if n > 0 else (Decimal(1), Decimal(1))


def napier(n: int):
    return (Decimal(n), Decimal(n - 1 if n > 1 else 1)) if n > 0 else (Decimal(2), Decimal(1))


def pi(n: int):
    term = 2 * n - 1
    return (Decimal(6), Decimal(term * term)) if n > 0 else (Decimal(3), Decimal(1))


def calc(f, terms: int) -> Decimal:
    temp = Decimal(0)
    for ni in range(terms, 0, -1):
        a, b = f(ni)
        temp = b / (a + temp)
    a0, _ = f(0)
    return a0 + temp


if __name__ == "__main__":
    n_terms = 200
    
    sqrt2_approx = calc(sqrt2, n_terms)
    e_approx = calc(napier, n_terms)
    pi_approx = calc(pi, n_terms)
    
    # Fully ASCII-compatible output
    print("sqrt(2) ~", sqrt2_approx.quantize(Decimal('1e-50')))
    print("e       ~", e_approx.quantize(Decimal('1e-50')))
    print("pi      ~", pi_approx.quantize(Decimal('1e-50')))