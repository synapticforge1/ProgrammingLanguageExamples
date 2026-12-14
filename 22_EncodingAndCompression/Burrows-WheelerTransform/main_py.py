# Rosetta Code: Burrows–Wheeler transform - https://rosettacode.org/wiki/Burrows%E2%80%93Wheeler_transform
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from functools import cmp_to_key

STX, ETX = '\002', '\003'

def compare_strings(a, b):
    return (a > b) - (a < b)

def bwt(s):
    if STX in s or ETX in s:
        raise ValueError("String can't contain STX or ETX")
    ss = STX + s + ETX
    table = [ss[i:] + ss[:i] for i in range(len(ss))]
    table.sort(key=cmp_to_key(compare_strings))
    return ''.join(row[-1] for row in table)

def ibwt(r):
    len_r = len(r)
    table = [''] * len_r
    for i in range(len_r):
        table = sorted([r[j] + table[j] for j in range(len_r)], key=cmp_to_key(compare_strings))
    for row in table:
        if row[-1] == ETX:
            return row[1:-1]

def make_printable(s):
    return s.replace(STX, '^').replace(ETX, '|')

def main():
    tests = [
        "banana",
        "appellee",
        "dogwood",
        "TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
        "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
        "\002ABC\003"
    ]
    for test in tests:
        t = make_printable(test)
        print(t)
        print(" --> ", end='')
        try:
            r = bwt(test)
            t = make_printable(r)
            print(t)
            s = ibwt(r)
            t = make_printable(s)
            print(" -->", t, "\n")
        except ValueError as e:
            print(e)

if __name__ == "__main__":
    main()