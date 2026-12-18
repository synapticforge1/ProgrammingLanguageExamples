# Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo 1.2 has no anonymous (lambda) functions and rejects a nested def that calls itself
# ("recursive references to nested functions are not supported"). The closest honest form: the
# recursive helper is a method of a private struct, so fib() itself never calls itself and the
# helper is not part of the public interface, as in main_py.py.


struct _Inner:
    @staticmethod
    def actual_fib(n: Int) -> Int:
        if n < 2:
            return n
        return Self.actual_fib(n - 1) + Self.actual_fib(n - 2)


def fib(n: Int) -> Optional[Int]:
    if n < 0:
        return None
    return _Inner.actual_fib(n)


def show(n: Int):
    var r = fib(n)
    if r:
        print("Fib(" + String(n) + ") =", r.value())
    else:
        print("Fib(" + String(n) + ") = None")


def main():
    show(-1)
    show(0)
    show(1)
    show(2)
    show(3)
    show(4)
    show(5)
    show(10)
