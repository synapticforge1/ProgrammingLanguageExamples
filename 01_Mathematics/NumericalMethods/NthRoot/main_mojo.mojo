# Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).


def nth_root(precision: Int, n: Int, x: Float64) -> Float64:
    var a = x / Float64(n)
    var threshold = 1.0 / 10.0**precision
    while True:
        # Newton's method: b = (1/n) * ((n-1)*a + x/(a**(n-1)))
        var b = (1.0 / Float64(n)) * (Float64(n - 1) * a + x / a ** (n - 1))
        if abs(a - b) < threshold:
            return b
        a = b


# Note (Mojo 1.2.0): format() takes no precision such as {:.30f}, so the digits are worked out with 64-bit integers.
def fixed(x: Float64, places: Int) -> String:
    # the exact value of x (1 <= x < 2^53) rounded to the given number of decimals (1 or more), a tie going to the even digit
    var one = 1 << 52  # the fraction of such a double is a whole number of 1/2^52
    var whole = Int(x)
    var frac = Int((x - Float64(whole)) * Float64(one))
    var digits = List[Int]()
    for _ in range(places):
        frac *= 10
        digits.append(frac // one)
        frac %= one
    if frac > one // 2 or (frac == one // 2 and digits[places - 1] % 2 == 1):
        var i = places - 1
        while i >= 0 and digits[i] == 9:
            digits[i] = 0
            i -= 1
        if i >= 0:
            digits[i] += 1
        else:
            whole += 1
    return String(whole) + "." + "".join(digits)


def root_name(n: Int) -> String:
    if n == 1:
        return "identity"
    if n == 2:
        return "square root"
    if n == 3:
        return "cube root"
    return String(n) + "th root"


def print_nth_root_table(header: String, inputs: List[List[Int]]):
    print(header)
    print("-" * 50)
    for i in range(len(inputs)):
        var precision = inputs[i][0]
        var n = inputs[i][1]
        var x = inputs[i][2]
        var desc = root_name(n) + " of " + String(x) + " at precision " + String(precision)
        desc += " " * (40 - desc.byte_length())
        print(desc, "->", fixed(nth_root(precision, n, Float64(x)), precision))


def main():
    print_nth_root_table("Nth Root:", [[10, 5, 34], [20, 10, 42], [30, 2, 5]])
