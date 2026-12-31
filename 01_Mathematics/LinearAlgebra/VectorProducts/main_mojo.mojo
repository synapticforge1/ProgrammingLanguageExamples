# Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def crossp(a: List[Int], b: List[Int]) -> List[Int]:
    return [
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0],
    ]


def dotp(a: List[Int], b: List[Int]) -> Int:
    var total = 0
    for i in range(len(a)):
        total += a[i] * b[i]
    return total


def scalartriplep(a: List[Int], b: List[Int], c: List[Int]) -> Int:
    return dotp(a, crossp(b, c))


def vectortriplep(a: List[Int], b: List[Int], c: List[Int]) -> List[Int]:
    return crossp(a, crossp(b, c))


def show(v: List[Int]) -> String:
    return "(" + ", ".join(v) + ")"


def main():
    var a: List[Int] = [3, 4, 5]
    var b: List[Int] = [4, 3, 5]
    var c: List[Int] = [-5, -12, -13]
    print("a = " + show(a) + ";  b = " + show(b) + ";  c = " + show(c))
    print("a . b = " + String(dotp(a, b)))
    print("a x b = " + show(crossp(a, b)))
    print("a . (b x c) = " + String(scalartriplep(a, b, c)))
    print("a x (b x c) = " + show(vectortriplep(a, b, c)))
