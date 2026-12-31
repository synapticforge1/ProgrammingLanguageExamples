# Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
# Transliterated from main_kt.kt (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.math import inf, isinf, isfinite


def tf(b: Bool) -> String:
    return "true" if b else "false"


def show(x: Float64):
    print(tf(isinf(x)))
    print(tf(isfinite(x)))
    print(tf(x < 0) + " " + tf(x > 0))


def main():
    var p = inf[DType.float64]()  # +∞
    show(p)
    show(-p)  # -∞
