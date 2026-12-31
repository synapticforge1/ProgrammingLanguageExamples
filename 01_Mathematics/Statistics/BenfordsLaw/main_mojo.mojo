# Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no big integer, so the numbers are kept exactly in limbs of 18 decimal digits, lowest limb first.
from std.math import log10

comptime base: UInt64 = 1_000_000_000_000_000_000


# a + b, where b has at least as many limbs as a
def add(a: List[UInt64], b: List[UInt64]) -> List[UInt64]:
    var sum = List[UInt64]()
    var carry: UInt64 = 0
    for i in range(len(b)):
        var s = b[i] + carry
        if i < len(a):
            s += a[i]
        sum.append(s % base)
        carry = s // base
    if carry > 0:
        sum.append(carry)
    return sum^


def generate_fibonacci(n: Int) -> List[List[UInt64]]:
    var fib: List[List[UInt64]] = [[1], [1]]
    for i in range(2, n):
        var next = add(fib[i - 2], fib[i - 1])
        fib.append(next^)
    return fib^


# the first digit of the highest limb
def first_digit(number: List[UInt64]) -> Int:
    var limb = number[len(number) - 1]
    while limb >= 10:
        limb //= 10
    return Int(limb)


def pad(s: String) -> String:
    return s + " " * (12 - s.byte_length())


# six decimals of 0 <= x < 1 (Mojo has no "%.6f" formatter)
def fixed6(x: Float64) -> String:
    var digits = String(Int(round(x * 1e6)))
    return "0." + "0" * (6 - digits.byte_length()) + digits


def main():
    var numbers = generate_fibonacci(1000)

    var first_digits = List[Int](length=10, fill=0)
    for number in numbers:
        first_digits[first_digit(number)] += 1

    print(pad("digit") + pad("actual") + pad("expected"))
    for i in range(1, 10):
        var actual = Float64(first_digits[i]) / Float64(len(numbers))
        var expected = log10(1.0 + 1.0 / Float64(i))
        print(pad(String(i)) + pad(fixed6(actual)) + pad(fixed6(expected)))
