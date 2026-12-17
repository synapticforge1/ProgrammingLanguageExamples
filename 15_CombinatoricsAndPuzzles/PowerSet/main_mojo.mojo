# Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

def powersetlist(s: List[Int]) -> List[List[Int]]:
    var r = List[List[Int]]()
    r.append(List[Int]())
    for e in s:
        var line = "r: " + String(r)
        while line.byte_length() < 3 + 55:
            line += " "
        print(line, "e:", e)
        var n = len(r)
        for i in range(n):
            var x = r[i].copy()
            x.append(e)
            r.append(x^)
    return r^

def main():
    var s: List[Int] = [0, 1, 2, 3]
    var result = powersetlist(s)
    print()
    print("powersetlist(" + String(s) + ") =")
    print("  " + String(result))
