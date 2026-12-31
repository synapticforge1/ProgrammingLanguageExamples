# Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def F(n: Int, x: Int, y: Int) -> Int:
    if n == 0:
        return x + y
    elif y == 0:
        return x
    else:
        return F(n - 1, F(n, x, y - 1), F(n, x, y - 1) + y)


def main():
    print("F(1,3,3) = ", F(1, 3, 3))
