# Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# A complex number is a (real, imaginary) pair of Float64 here, so the test is the same as main_py.py.
from std.math import floor, isfinite, nan, inf


def isint(re: Float64, im: Float64 = 0.0) -> Bool:
    return im == 0.0 and isfinite(re) and re == floor(re)


def py(b: Bool) -> String:
    if b:
        return "True"
    return "False"


def main():
    var re: List[Float64] = [1.0, 2.0, 3.0, 4.1, 3.0, 5.6]
    var im: List[Float64] = [0.0, 0.0, 0.0, 0.0, 4.0, 0.0]
    var parts: List[String] = []
    for i in range(len(re)):
        parts.append(py(isint(re[i], im[i])))
    print("[" + ", ".join(parts) + "]")

    print(py(isint(25.000000)))
    print(py(isint(24.999999)))
    print(py(isint(25.000100)))
    print(py(isint(-2.1e120)))
    print(py(isint(-5e-2)))
    print(py(isint(nan[DType.float64]())))
    print(py(isint(inf[DType.float64]())))
    print(py(isint(5.0, 0.0)))
    print(py(isint(5.0, -5.0)))
