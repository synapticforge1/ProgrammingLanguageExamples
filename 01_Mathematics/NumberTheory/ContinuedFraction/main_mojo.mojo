# Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no big decimal or big integer, so the fraction is held exactly as P/Q in a small big-number type (128 limbs of 9
# decimal digits): backward loop P, Q = b*Q, a*Q + P (temp = b / (a + temp)), then the 50 digits by long division with
# repeated subtraction, rounded half to even.
comptime n_limbs = 128
comptime base = 1000000000


def from_int(v: Int) -> List[Int]:
    var r = List[Int](length=n_limbs, fill=0)
    r[0] = v
    return r^


def mul_small(x: List[Int], k: Int) -> List[Int]:
    var r = List[Int](length=n_limbs, fill=0)
    var c = 0
    for i in range(n_limbs):
        var v = x[i] * k + c
        r[i] = v % base
        c = v // base
    return r^


def add_big(x: List[Int], y: List[Int]) -> List[Int]:
    var r = List[Int](length=n_limbs, fill=0)
    var c = 0
    for i in range(n_limbs):
        var v = x[i] + y[i] + c
        r[i] = v % base
        c = v // base
    return r^


def cmp_big(x: List[Int], y: List[Int]) -> Int:
    for j in range(n_limbs):
        var i = n_limbs - 1 - j
        if x[i] != y[i]:
            return -1 if x[i] < y[i] else 1
    return 0


def sub_big(mut x: List[Int], y: List[Int]):
    var borrow = 0
    for i in range(n_limbs):
        var v = x[i] - y[i] - borrow
        if v < 0:
            v += base
            borrow = 1
        else:
            borrow = 0
        x[i] = v


# (a, b) for term n of sqrt(2) (kind 0), Napier's constant (1) or pi (2); n = 0 gives a0
def coef(kind: Int, n: Int) -> Tuple[Int, Int]:
    if kind == 0:
        return (2 if n > 0 else 1, 1)
    if kind == 1:
        return (n if n > 0 else 2, n - 1 if n > 1 else 1)
    return (6 if n > 0 else 3, (2 * n - 1) * (2 * n - 1))


def calc(kind: Int, n: Int) -> String:
    var p = from_int(0)
    var q = from_int(1)
    for j in range(n):
        var ni = n - j
        var ab = coef(kind, ni)
        var np = mul_small(q, ab[1])
        q = add_big(mul_small(q, ab[0]), p)
        p = np^
    var r = add_big(mul_small(q, coef(kind, 0)[0]), p)
    var digits = List[Int](length=51, fill=0)
    for k in range(51):
        if k > 0:
            r = mul_small(r, 10)
        var dg = 0
        while cmp_big(r, q) >= 0:
            sub_big(r, q)
            dg += 1
        digits[k] = dg
    var c = cmp_big(mul_small(r, 2), q)
    if c > 0 or (c == 0 and digits[50] % 2 == 1):
        for j in range(51):
            var k = 50 - j
            digits[k] += 1
            if digits[k] < 10:
                break
            digits[k] = 0
    var s = String(digits[0]) + "."
    for k in range(1, 51):
        s += String(digits[k])
    return s^


def main():
    print("sqrt(2) ~ " + calc(0, 200))
    print("e       ~ " + calc(1, 200))
    print("pi      ~ " + calc(2, 200))
