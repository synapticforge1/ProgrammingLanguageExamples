# Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo 1.2 differs from main_py.py: it has no closures that can be returned or stored (a function type cannot be a
# struct field or a return value), so partial application is done at compile time: fs[f] fixes the first
# argument f as a compile-time parameter, and fs[f1] is a function of the rest (Python fsf1 = partial(fs, f1)).
# Python's variadic *x is a List[Int].


def fs[f: def(Int) thin -> Int](x: List[Int]) -> List[Int]:
    var out: List[Int] = []
    for a in x:
        out.append(f(a))
    return out^


def f1(a: Int) -> Int:
    return a * 2


def f2(a: Int) -> Int:
    return a * a


def main() raises:
    var xs: List[Int] = [1, 2, 3, 4]
    print(fs[f1](xs))
    print(fs[f2](xs))
