# Rosetta Code: Burrows–Wheeler transform - https://rosettacode.org/wiki/Burrows%E2%80%93Wheeler_transform
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

comptime STX = "\x02"
comptime ETX = "\x03"


def bwt(s: String) raises -> String:
    if STX in s or ETX in s:
        raise Error("String can't contain STX or ETX")
    var ss = STX + s + ETX
    var n = ss.byte_length()
    var table: List[String] = []
    for i in range(n):
        var tail = String(ss[byte=i:n])
        var head = String(ss[byte=0:i])
        table.append(tail + head)
    sort(table)
    var out = String()
    for row in table:
        out += String(row[byte = n - 1 : n])
    return out


def ibwt(r: String) -> String:
    var n = r.byte_length()
    var table: List[String] = []
    for _ in range(n):
        table.append(String())
    for _ in range(n):
        var nxt: List[String] = []
        for j in range(n):
            nxt.append(String(r[byte=j:j + 1]) + table[j])
        sort(nxt)
        table = nxt^
    for row in table:
        var m = row.byte_length()
        if String(row[byte = m - 1 : m]) == ETX:
            return String(row[byte = 1 : m - 1])
    return String()


def make_printable(s: String) -> String:
    return s.replace(STX, "^").replace(ETX, "|")


def main() raises:
    var tests: List[String] = [
        "banana",
        "appellee",
        "dogwood",
        "TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
        "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
        "\x02ABC\x03",
    ]
    for test in tests:
        print(make_printable(test))
        print(" --> ", end="")
        try:
            var r = bwt(test)
            print(make_printable(r))
            var s = ibwt(r)
            print(" -->", make_printable(s), "\n")
        except e:
            print(e)
