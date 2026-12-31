# Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: the program is read from rsc/subleqCode.txt (shared by all languages) instead of being embedded; the output is the same.
# This is an example of a virtual machine
import sys

def subleq(a):
    i = 0
    try:
        while i >= 0:
            if a[i] == -1:
                a[a[i + 1]] = ord(sys.stdin.read(1))
            elif a[i + 1] == -1:
                print(chr(a[a[i]]), end="")
            else:
                a[a[i + 1]] -= a[a[i]]
                if a[a[i + 1]] <= 0:
                    i = a[i + 2]
                    continue
            i += 3
    except (ValueError, IndexError, KeyboardInterrupt):
        print("abort")
        print(a)

# rsc/subleqCode.txt: the number of words, then the words (the task's "Hello, world!" machine code)
with open("rsc/subleqCode.txt") as f:
    subleq(list(map(int, f.read().split()))[1:])
