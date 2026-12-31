# Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

def sort_str(word: String) -> String:
    var codes = List[Int]()
    for b in word.as_bytes():
        codes.append(Int(b))
    sort(codes)
    var out = String()
    for c in codes:
        out += chr(c)
    return out^


def is_deranged(a: String, b: String) -> Bool:
    var x = a.as_bytes()
    var y = b.as_bytes()
    for i in range(len(x)):
        if x[i] == y[i]:
            return False
    return True


def main() raises:
    var words: List[String] = []
    with open("rsc/unixdict.txt", "r") as f:
        for line in f.read().split("\n"):
            var w = String(line.strip())
            if w.byte_length() > 0:
                words.append(w)

    # group by length
    var max_len = 0
    for w in words:
        if w.byte_length() > max_len:
            max_len = w.byte_length()

    var length = max_len
    while length > 0:
        # group words of this length by sorted letters, in first-seen order
        var keys: List[String] = []
        var groups = Dict[String, List[String]]()
        for w in words:
            if w.byte_length() == length:
                var k = sort_str(w)
                if k not in groups:
                    keys.append(k)
                    groups[k] = [w]
                else:
                    groups[k].append(w)
        for k in keys:
            var g = groups[k].copy()
            for i in range(len(g)):
                for j in range(i + 1, len(g)):
                    if is_deranged(g[i], g[j]):
                        print(g[i], g[j])
                        return
        length -= 1
    print("No deranged anagrams were found")
