# Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.math import pow


def apply(op: String, y: Float64, x: Float64) -> Float64:
    if op == "+":
        return y + x
    if op == "-":
        return y - x
    if op == "*":
        return y * x
    if op == "/":
        return y / x
    return pow(y, x)


def main() raises:
    var a: List[Float64] = []
    var tokens = String("3 4 2 * 1 5 - 2 3 ^ ^ / +").split()
    for t in tokens:
        var c = String(t)
        if c == "+" or c == "-" or c == "*" or c == "/" or c == "^":
            var x = a.pop()
            var y = a.pop()
            a.append(apply(c, y, x))
        else:
            a.append(atof(c))
        print(c, a)
