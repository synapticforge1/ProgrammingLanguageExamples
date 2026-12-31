# Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
from std.math import sqrt


struct Random:
    var state: Int

    def __init__(out self):
        self.state = 1

    def next_number(mut self) -> Float64:
        self.state = self.state * 48271 % 2147483647
        return Float64(self.state) / 2147483647.0


def sd1(numbers: List[Float64]) -> Tuple[Float64, Float64]:
    if len(numbers) == 0:
        return (0.0, 0.0)
    var total = 0.0
    for n in numbers:
        total += n
    var mean = total / Float64(len(numbers))
    var squares = 0.0
    for n in numbers:
        squares += (n - mean) ** 2
    return (sqrt(squares / Float64(len(numbers))), mean)


def sd2(numbers: List[Float64]) -> Tuple[Float64, Float64]:
    if len(numbers) == 0:
        return (0.0, 0.0)
    var sx = 0.0
    var sxx = 0.0
    var n = 0.0
    for x in numbers:
        sx += x
        sxx += x * x
        n += 1.0
    return (sqrt(n * sxx - sx * sx) / n, sx / n)


# Note (Mojo 1.2.0): format() takes no precision such as {:.6f}, so fixed6() writes the decimals by hand (0 <= x < 1).
def fixed6(x: Float64) -> String:
    var digits = String(Int(x * 1000000.0 + 0.5))
    return "0." + "0" * (6 - digits.byte_length()) + digits


def histogram(numbers: List[Float64]):
    var h = List[Int](length=10, fill=0)
    var maxwidth = 50  # characters
    for n in numbers:
        h[Int(n * 10.0)] += 1
    var mx = 0
    for i in h:
        mx = max(mx, i)
    print()
    for n in range(10):
        print(Float64(n) / 10.0, ": ", "+" * (h[n] * maxwidth // mx), sep="")
    print()


def main():
    var random = Random()
    for i in range(1, 6):
        var n = List[Float64]()
        for _ in range(10**i):
            n.append(random.next_number())
        print("\n##\n## ", 10**i, " numbers\n##", sep="")
        var a = sd1(n)
        print("  Naive  method: sd: ", fixed6(a[0]), ", mean: ", fixed6(a[1]), sep="")
        var b = sd2(n)
        print("  Second method: sd: ", fixed6(b[0]), ", mean: ", fixed6(b[1]), sep="")
        histogram(n)
