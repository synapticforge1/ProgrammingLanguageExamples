# Original benchmark from this collection (not a Rosetta Code task): Nsieve
# Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no format specs, so the width-8 columns are padded by hand.
from std.sys import argv


def pad8(x: Int) -> String:
    var s = String(x)
    var r = String("")
    for _ in range(8 - s.byte_length()):
        r += " "
    return r + s


def nsieve(n: Int):
    var count = 0
    var flags = List[Bool](length=n, fill=False)
    for i in range(2, n):
        if not flags[i]:
            count += 1
            for j in range(i << 1, n, i):
                flags[j] = True
    print("Primes up to", pad8(n), pad8(count))


def main() raises:
    var n = 4
    var a = argv()
    if len(a) > 1:
        n = Int(a[1])
    for i in range(3):
        nsieve(10000 << (n - i))
