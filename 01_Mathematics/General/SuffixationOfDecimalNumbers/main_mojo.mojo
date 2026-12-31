# Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no format spec for floats, so fixed(value, digits) scales by 10**digits, rounds to an integer
# and inserts the decimal point (the scaled values here are below 1000, so the product is exact enough).
from std.math import floor, log


def fixed(value: Float64, digits: Int) -> String:
    var scaled = Int(round(value * Float64(10) ** Float64(digits)))
    var s = String(scaled)
    if digits == 0:
        return s
    while s.byte_length() <= digits:
        s = "0" + s
    var cut = s.byte_length() - digits
    var head = String(s[byte=0:cut])
    var tail = String(s[byte=cut : s.byte_length()])
    return head + "." + tail


# digits < 0: not given; base is 10 or 2
def suffize(input: String, digits: Int, base: Int) raises -> String:
    var suffixes: List[String] = ["", "K", "M", "G", "T", "P", "E", "Z", "Y", "X", "W", "V", "U", "googol"]
    var exponent_distance = 10 if base == 2 else 3
    var num = String(input.strip()).replace(",", "")
    var sign = String("")
    if num.startswith("+") or num.startswith("-"):
        sign = String(num[byte=0:1])
        var after = String(num[byte=1 : num.byte_length()])
        num = after^
    var value = atof(num)
    if value < 0.0:
        value = -value

    var suffix_index = 0
    if base == 10 and value >= 1e100:
        suffix_index = 13
        value /= 1e100
    elif value > 1.0:
        var magnitude = floor(log(value) / log(Float64(base)))
        suffix_index = min(Int(floor(magnitude / Float64(exponent_distance))), 12)
        value /= Float64(base) ** Float64(exponent_distance * suffix_index)

    var num_str: String
    if digits >= 0:
        num_str = fixed(value, digits)
    else:
        var raw = fixed(value, 3)
        var no_zeros = String(raw.rstrip("0"))
        num_str = String(no_zeros.rstrip("."))
    return sign + num_str + suffixes[suffix_index] + ("i" if base == 2 else "")


struct Test(Copyable, Movable):
    var num: String
    var digits: Int  # -1: not given
    var base: Int  # 0: not given

    def __init__(out self, num: String, digits: Int, base: Int):
        self.num = num
        self.digits = digits
        self.base = base


def main() raises:
    var tests: List[Test] = [
        Test("87,654,321", -1, 0),
        Test("-998,877,665,544,332,211,000", 3, 0),
        Test("+112,233", 0, 0),
        Test("16,777,216", 1, 0),
        Test("456,789,100,000,000", 2, 0),
        Test("456,789,100,000,000", 2, 10),
        Test("456,789,100,000,000", 5, 2),
        Test("456,789,100,000.000e+00", 0, 10),
        Test("+16777216", -1, 2),
        Test("1.2e101", -1, 0),
    ]
    for i in range(len(tests)):
        var label = tests[i].num.copy()
        if tests[i].digits >= 0 or tests[i].base != 0:
            if tests[i].digits >= 0:
                label += " " + String(tests[i].digits)
            else:
                label += " None"
        if tests[i].base != 0:
            label += " " + String(tests[i].base)
        var b = 10 if tests[i].base == 0 else tests[i].base
        print(label + " : " + suffize(tests[i].num, tests[i].digits, b))
