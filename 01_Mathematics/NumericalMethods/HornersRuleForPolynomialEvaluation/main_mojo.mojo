# Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def horner(coeffs: List[Int], x: Int) -> Int:
    var acc = 0
    for c in reversed(coeffs):
        acc = acc * x + c
    return acc


def main():
    print(horner([-19, 7, -4, 6], 3))
