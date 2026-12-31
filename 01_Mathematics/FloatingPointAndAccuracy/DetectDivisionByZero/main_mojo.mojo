# Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo does not raise on a zero divisor, so the quotient is tested instead (as main_v.v does).
from std.math import isinf, isnan


def div_check(x: Float64, y: Float64) -> String:
    var q = x / y
    if isinf(q) or isnan(q):
        return "Attempt to divide by zero"
    return String(q)


def main():
    print(div_check(0, 40))
    print(div_check(40, 0))
