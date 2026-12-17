# Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

def multisplit(text: String, sep: List[String]) -> String:
    var n = text.byte_length()
    var out = String("[")
    var first = True
    var lastmatch = 0
    var i = 0
    while i < n:
        var found = False
        for j in range(len(sep)):
            var m = sep[j].byte_length()
            if text.startswith(sep[j], i):
                if i > lastmatch:
                    if not first:
                        out += ", "
                    first = False
                    out += repr(String(text[byte=lastmatch:i]))
                if not first:
                    out += ", "
                first = False
                out += "(" + String(j) + ", " + String(i) + ")"
                lastmatch = i + m
                i += m
                found = True
                break
        if not found:
            i += 1
    if i > lastmatch:
        if not first:
            out += ", "
        out += repr(String(text[byte=lastmatch:i]))
    out += "]"
    return out

def main():
    var s1: List[String] = ["==", "!=", "="]
    var s2: List[String] = ["!=", "==", "="]
    print(multisplit("a!===b=!=c", s1))
    print(multisplit("a!===b=!=c", s2))
