# Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.collections import Dict


def before(a: String, b: String) -> Bool:
    # Order by descending length, then ascending text (byte order).
    var la = a.byte_length()
    var lb = b.byte_length()
    if la != lb:
        return la > lb
    return a < b


def descending(a: Int, b: Int) -> Bool:
    return a > b


def fmt_list(xs: List[String]) -> String:
    var out = String("[")
    for i in range(len(xs)):
        if i > 0:
            out += ", "
        out += repr(xs[i])
    out += "]"
    return out


def main() raises:
    var words: List[String] = []
    with open("rsc/unixdict.txt", "r") as f:
        var raw = f.read()
        for line in raw.split("\n"):
            var w = String(String(line).strip())
            if w.byte_length() > 0:
                words.append(w)

    # key = common letter count when every distinct letter occurs equally often
    var groups = Dict[Int, List[String]]()
    for w in words:
        var counts = Dict[Int, Int]()
        for b in w.lower().as_bytes():
            var c = Int(b)
            counts[c] = counts.get(c, 0) + 1
        var key = 0
        var same = True
        var first = True
        for item in counts.items():
            if first:
                key = item.value
                first = False
            elif item.value != key:
                same = False
        if same and key > 0:
            if key not in groups:
                groups[key] = []
            groups[key].append(w)

    var keys: List[Int] = []
    for k in groups.keys():
        keys.append(k)
    sort(keys, cmp_fn=descending)

    for k in keys:
        var group = groups[k].copy()
        sort(group, cmp_fn=before)
        groups[k] = group.copy()
        if k > 1:
            print("(" + String(len(group)) + ") " + String(k) + "-isograms: " + fmt_list(group))

    var min_chars = 10
    var large: List[String] = []
    if 1 in groups:
        for w in groups[1]:
            if w.byte_length() > min_chars:
                large.append(w)
    print()
    print("(" + String(len(large)) + ") heterograms with more than " + String(min_chars) + " chars:")
    print(fmt_list(large))
