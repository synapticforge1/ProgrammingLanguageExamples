# Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no "%.0f" format spec, so a whole-number Float64 is converted to UInt128 and printed as an integer.


def prime_factors(n0: UInt64) -> List[UInt64]:
    var n = n0
    var factors: List[UInt64] = []
    if n < 2:
        return factors^
    var inc: List[UInt64] = [4, 2, 4, 2, 4, 6, 2, 6]
    while n % 2 == 0:
        factors.append(2)
        n //= 2
    while n % 3 == 0:
        factors.append(3)
        n //= 3
    while n % 5 == 0:
        factors.append(5)
        n //= 5
    var k: UInt64 = 7
    var i = 0
    while k * k <= n:
        if n % k == 0:
            factors.append(k)
            n //= k
        else:
            k += inc[i]
            i = (i + 1) % 8
    if n > 1:
        factors.append(n)
    return factors^


def D(n: Float64) -> Float64:
    if n < 0:
        return -D(-n)
    if n < 2:
        return 0.0
    var factors: List[UInt64]
    if n < 1e19:
        factors = prime_factors(UInt64(n))
    else:
        var g = UInt64(n / 100)
        factors = prime_factors(g)
        factors.append(2)
        factors.append(2)
        factors.append(5)
        factors.append(5)
    var length = len(factors)
    if length == 1:
        return 1.0
    if length == 2:
        return Float64(factors[0] + factors[1])
    var first = Float64(factors[0])
    var d = n / first
    return D(d) * first + d


def pad_left(s: String, width: Int) -> String:
    var out = s
    var pad = width - s.byte_length()
    while pad > 0:
        out = " " + out
        pad -= 1
    return out^


def main() raises:
    var ad: List[Int] = []
    for n in range(-99, 101):
        ad.append(Int(D(Float64(n))))
    for n in range(200):
        print(pad_left(String(ad[n]), 4), end=" ")
        if (n + 1) % 10 == 0:
            print()
    print()
    var pow: Float64 = 1.0
    for m in range(1, 21):
        pow *= 10.0
        var whole = UInt128(D(pow) / 7.0)
        print("D(10^" + pad_left(String(m), 2) + ") / 7 = " + String(whole))
