# Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no Counter, so letter counts are a 26-slot List[Int] (the dictionary is lowercase ASCII).

comptime GRID = "ndeokgelw"


def counts(s: String) -> List[Int]:
    var c = List[Int](length=26, fill=0)
    for b in s.as_bytes():
        var i = Int(b) - 97
        if i >= 0 and i < 26:
            c[i] += 1
    return c^


def main() raises:
    var gridcount = counts(GRID)
    var mid = GRID.as_bytes()[4]
    var text: String
    with open("rsc/unixdict.txt", "r") as f:
        text = f.read()
    var found = List[String]()
    for piece in text.lower().split():
        var w = String(piece)
        var n = w.byte_length()
        if n < 3 or n > 9:
            continue
        var has_mid = False
        for b in w.as_bytes():
            if b == mid:
                has_mid = True
        if not has_mid:
            continue
        var wc = counts(w)
        var ok = True
        for i in range(26):
            if wc[i] > gridcount[i]:
                ok = False
        if ok:
            found.append(w)
    if len(found) > 0:
        print("Found", len(found), "words:")
        for w in found:
            print(w)
    else:
        print("No words found.")
