# Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no big integer type. The largest p is 167 bits, so numbers are UInt256 (Scalar[DType.uint256]); a product
# of two would overflow, so mul_mod multiplies by shifting and adding, keeping every value below 2p.
from std.testing import assert_equal

comptime U256 = Scalar[DType.uint256]


def add_mod(a: U256, b: U256, p: U256) -> U256:
    var s = a + b
    return s - p if s >= p else s


def mul_mod(a: U256, b: U256, p: U256) -> U256:
    var result: U256 = 0
    var x = a
    var y = b
    while y > 0:
        if y & 1 == 1:
            result = add_mod(result, x, p)
        x = add_mod(x, x, p)
        y >>= 1
    return result


def pow_mod(base: U256, exp: U256, p: U256) -> U256:
    var result: U256 = 1
    var b = base
    var e = exp
    while e > 0:
        if e & 1 == 1:
            result = mul_mod(result, b, p)
        b = mul_mod(b, b, p)
        e >>= 1
    return result


def legendre(a: U256, p: U256) -> U256:
    return pow_mod(a, (p - 1) >> 1, p)


def tonelli(n: U256, p: U256) raises -> U256:
    assert_equal(legendre(n, p), 1, "not a square (mod p)")
    var q = p - 1
    var s = 0
    while q & 1 == 0:
        q >>= 1
        s += 1
    if s == 1:
        return pow_mod(n, (p + 1) >> 2, p)
    var z: U256 = 2
    while legendre(z, p) != p - 1:
        z += 1
    var c = pow_mod(z, q, p)
    var r = pow_mod(n, (q + 1) >> 1, p)
    var t = pow_mod(n, q, p)
    var m = s
    while t != 1:
        var t2 = mul_mod(t, t, p)
        var i = 1
        while i < m and t2 != 1:
            t2 = mul_mod(t2, t2, p)
            i += 1
        var b = pow_mod(c, U256(1) << U256(m - i - 1), p)
        r = mul_mod(r, b, p)
        c = mul_mod(b, b, p)
        t = mul_mod(t, c, p)
        m = i
    return r


def test(n: U256, p: U256) raises:
    var r = tonelli(n, p)
    assert_equal(mul_mod(r, r, p), n)
    print("n =", n, "p =", p)
    print("\t  roots :", r, p - r)


def main() raises:
    test(10, 13)
    test(56, 101)
    test(1030, 10009)
    test(44402, 100049)
    test(665820697, 1000000009)
    test(881398088036, 1000000000039)
    test(41660815127637347468140745042827704103445750172002, U256(10) ** 50 + 577)
