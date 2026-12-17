# Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def starts_at(s: String, sub: String, i: Int) -> Bool:
    var sb = s.as_bytes()
    var pb = sub.as_bytes()
    if i + len(pb) > len(sb):
        return False
    for k in range(len(pb)):
        if sb[i + k] != pb[k]:
            return False
    return True


def main():
    var s1 = String("abracadabra")
    var s2 = String("abra")
    var n1 = s1.byte_length()
    var n2 = s2.byte_length()
    print(s1, "begins with", s2 + ":", starts_at(s1, s2, 0))
    print(s1, "ends with", s2 + ":", starts_at(s1, s2, n1 - n2))
    var found: List[String] = []
    for i in range(n1):
        if starts_at(s1, s2, i):
            found.append(String(i))
    if len(found) > 0:
        var out = String()
        for j in range(len(found)):
            if j > 0:
                out += ", "
            out += found[j]
        print(s1, "contains", s2, "at these indices:", out)
    else:
        print(s1, "does not contain", s2 + ".")
