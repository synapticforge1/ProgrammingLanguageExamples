# Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no big integer type (Int, UInt128 and UInt256 are too small for 183231 digits), so the power uses a small
# digit-array integer: little-endian limbs in base 10^9, and 5^(4^(3^2)) = 5^(2^18) is 18 squarings of 5.

comptime base = 1_000_000_000


def square(a: List[UInt64]) -> List[UInt64]:
    var n = len(a)
    var r = List[UInt64](length=n * 2, fill=0)
    for i in range(n):
        var carry: UInt64 = 0
        var ai = a[i]
        for j in range(n):
            var cur = r[i + j] + ai * a[j] + carry
            r[i + j] = cur % UInt64(base)
            carry = cur // UInt64(base)
        r[i + n] = carry
    while len(r) > 1 and r[len(r) - 1] == 0:
        _ = r.pop()
    return r^


def main() raises:
    var a: List[UInt64] = [5]
    for _ in range(18):
        a = square(a)
    var s = String(a[len(a) - 1])
    var i = len(a) - 2
    while i >= 0:
        var t = String(a[i])
        s += "0" * (9 - t.byte_length()) + t
        i -= 1
    var n = s.byte_length()
    print(
        "5**4**3**2 = " + String(s[byte=0:20]) + "..." + String(s[byte=n - 20 : n]) + " and has " + String(n) + " digits"
    )
