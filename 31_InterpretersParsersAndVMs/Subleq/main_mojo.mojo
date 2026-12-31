# Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# This is an example of a virtual machine
# Changed: out-of-range addresses are checked explicitly (Mojo has no catchable IndexError); input of -1 reads stdin.
from std.sys import stdin


def read_char() raises -> Int:
    var buf = List[UInt8](length=1, fill=0)
    var fd = stdin
    var n = fd.read_bytes(Span(buf))
    if n <= 0:
        return -1
    return Int(buf[0])


def subleq(mut a: List[Int]) raises:
    var i = 0
    var n = len(a)
    var out = String()
    var ok = True
    while i >= 0:
        if i + 2 >= n or a[i] >= n or a[i + 1] >= n or a[i] < -1 or a[i + 1] < -1:
            ok = False
            break
        if a[i] == -1:
            a[a[i + 1]] = read_char()
        elif a[i + 1] == -1:
            if a[a[i]] < 0 or a[a[i]] > 0x10FFFF:
                ok = False
                break
            out += chr(a[a[i]])
        else:
            a[a[i + 1]] -= a[a[i]]
            if a[a[i + 1]] <= 0:
                i = a[i + 2]
                continue
        i += 3
    print(out, end="")
    if not ok:
        print("abort")
        print(a)


def main() raises:
    # rsc/subleqCode.txt: the number of words, then the words (the task's "Hello, world!" machine code)
    var text: String
    with open("rsc/subleqCode.txt", "r") as f:
        text = f.read()
    var a = [atol(tok) for tok in text.split()[1:]]
    subleq(a)
