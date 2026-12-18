# Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo resolves top-level functions across the whole module, so F and M call each other with no forward declaration.


def F(n: Int) -> Int:
    return 1 if n == 0 else n - M(F(n - 1))


def M(n: Int) -> Int:
    return 0 if n == 0 else n - F(M(n - 1))


def main():
    var f: List[Int] = []
    var m: List[Int] = []
    for n in range(20):
        f.append(F(n))
        m.append(M(n))
    print(f)
    print(m)
