# Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

def multiplication_table() -> List[List[Int]]:
    return [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
        [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
        [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
        [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
        [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
        [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
        [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
        [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
        [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
    ]

def permutation_table() -> List[List[Int]]:
    return [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
        [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
        [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
        [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
        [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
        [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
        [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
    ]

def verhoeffchecksum(n: Int, validate: Bool, terse: Bool, verbose: Bool):
    var mul = multiplication_table()
    var perm = permutation_table()
    var inv: List[Int] = [0, 4, 3, 2, 1, 5, 6, 7, 8, 9]
    var kind = "Validation" if validate else "Check digit"
    if verbose:
        print("\n" + kind, "calculations for", String(n) + ":\n\n i  ni  p[i,ni]   c\n------------------")
    var c = 0
    var text = String(n) if validate else String(10 * n)
    var digits = List[Int]()
    for b in text.as_bytes():
        digits.append(Int(b) - 48)
    var i = 0
    for k in range(len(digits) - 1, -1, -1):
        var ni = digits[k]
        var p = perm[i % 8][ni]
        c = mul[c][p]
        if verbose:
            var idx = String(i) if i >= 10 else " " + String(i)
            print(idx + "  " + String(ni) + "      " + String(p) + "    " + String(c))
        i += 1
    if verbose and not validate:
        print("\ninv(" + String(c) + ") = " + String(inv[c]))
    if not terse:
        if validate:
            print("\nThe validation for '" + String(n) + "' is " + ("correct" if c == 0 else "incorrect") + ".")
        else:
            print("\nThe check digit for '" + String(n) + "' is " + String(inv[c]) + ".")

def main():
    verhoeffchecksum(236, False, False, True)
    verhoeffchecksum(2363, True, False, True)
    verhoeffchecksum(2369, True, False, True)
    verhoeffchecksum(12345, False, False, True)
    verhoeffchecksum(123451, True, False, True)
    verhoeffchecksum(123459, True, False, True)
    verhoeffchecksum(123456789012, False, False, False)
    verhoeffchecksum(1234567890120, True, False, False)
    verhoeffchecksum(1234567890129, True, False, False)
