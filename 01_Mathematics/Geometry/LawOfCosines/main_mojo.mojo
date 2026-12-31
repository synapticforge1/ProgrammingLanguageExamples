# Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.math import sqrt


def isqrt(n: Int) -> Int:
    var r = Int(sqrt(Float64(n)))
    while r * r > n:
        r -= 1
    while (r + 1) * (r + 1) <= n:
        r += 1
    return r


def key(a: Int, b: Int, c: Int) -> Int:
    # one sortable number per sorted triple (every side is at most 10 000, below 16384)
    var lo = min(a, min(b, c))
    var hi = max(a, max(b, c))
    var mid = a + b + c - lo - hi
    return (lo * 16384 + mid) * 16384 + hi


# The sorted triples (a <= b <= c) of sides 1..n with a*a + b*b + coeff*a*b == c*c, lowest first, as keys.
def triples(n: Int, coeff: Int) -> List[Int]:
    var found: List[Int] = []
    for a in range(1, n + 1):
        for b in range(1, a + 1):
            var c2 = a * a + b * b + coeff * a * b
            var c = isqrt(c2)
            if c <= n and c * c == c2:
                found.append(key(a, b, c))
    sort(found)
    return found^


def main():
    print("Integer triangular triples for sides 1..13:")
    var angles: List[Int] = [90, 60, 120]
    var coeffs: List[Int] = [0, -1, 1]
    for k in range(3):
        var t = triples(13, coeffs[k])
        var parts: List[String] = []
        for v in t:
            parts.append("(" + String(v // 268435456) + ", " + String(v // 16384 % 16384) + ", " + String(v % 16384) + ")")
        var pad = " " if angles[k] < 100 else ""
        print("  " + pad + String(angles[k]) + " degrees has " + String(len(t)) + " solutions:")
        print("    [" + ", ".join(parts) + "]")
    var t60 = triples(10000, -1)
    var count = 0
    for v in t60:
        var x = v // 268435456
        var y = v // 16384 % 16384
        var z = v % 16384
        if x != y or y != z:
            count += 1
    print("Extra credit:", count)
