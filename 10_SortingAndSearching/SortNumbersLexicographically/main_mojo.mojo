# Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

def less(a: String, b: String) -> Bool:
    return a < b

def lex_order(n: Int) -> List[String]:
    var lo = 1
    var hi = n
    if n < 1:
        lo = n
        hi = 1
    var xs: List[String] = []
    for i in range(lo, hi + 1):
        xs.append(String(i))
    sort(xs, cmp_fn=less)
    return xs^

def main() raises:
    print("In lexicographical order:\n")
    var ns: List[Int] = [0, 5, 13, 21, -22]
    for n in ns:
        var s = String(n)
        while s.byte_length() < 3:
            s = " " + s
        print(s + ": [" + ", ".join(lex_order(n)) + "]")
