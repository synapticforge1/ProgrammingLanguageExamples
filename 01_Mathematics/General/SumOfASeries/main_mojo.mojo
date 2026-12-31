# Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no format spec for floats ({:.14f} fails), so the sum is scaled by 1e14, rounded to an Int and written
# as integer part, a dot and 14 zero-padded digits (the sum is below 2, so the scaled value fits an Int).
def invsqr(n: Float64) -> Float64:
    return 1 / (n * n)


def main():
    var start = 1
    var end = 1000
    var total: Float64 = 0.0
    for i in range(start, end + 1):
        total += invsqr(Float64(i))
    var scaled = Int(total * 1e14 + 0.5)
    var unit = 100000000000000
    var frac = String(scaled % unit)
    while frac.byte_length() < 14:
        frac = "0" + frac
    print(String(scaled // unit) + "." + frac)
