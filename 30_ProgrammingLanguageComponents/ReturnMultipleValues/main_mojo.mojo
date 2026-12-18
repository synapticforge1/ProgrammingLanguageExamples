# Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def addsub(x: Int, y: Int) -> Tuple[Int, Int]:
    return (x + y, x - y)


def main() raises:
    var sum, difference = addsub(33, 12)
    print("33 + 12 =", sum)
    print("33 - 12 =", difference)
