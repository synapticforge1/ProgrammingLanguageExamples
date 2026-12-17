# Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Python's %r becomes repr() for the strings and String() for the numbers, through two compare overloads
# that share one generic comparison routine.

def report[T: Comparable & Copyable](a: T, b: T, sa: String, sb: String):
    print()
    if a < b:
        print(sa, "is strictly less than", sb)
    if a <= b:
        print(sa, "is less than or equal to", sb)
    if a > b:
        print(sa, "is strictly greater than", sb)
    if a >= b:
        print(sa, "is greater than or equal to", sb)
    if a == b:
        print(sa, "is equal to", sb)
    if a != b:
        print(sa, "is not equal to", sb)

def compare(a: String, b: String):
    report(a, b, repr(a), repr(b))

def compare(a: Int, b: Int):
    report(a, b, String(a), String(b))

def main():
    compare("YUP", "YUP")
    compare("BALL", "BELL")
    compare("24", "123")
    compare(24, 123)
    compare(5, 5)
