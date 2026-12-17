# Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

def sorted_key(word: String) -> String:
    var bytes = List[UInt8]()
    for b in word.as_bytes():
        bytes.append(b)
    sort(bytes)
    return String(unsafe_from_utf8=bytes)


def main() raises:
    var text: String
    with open("rsc/unixdict.txt", "r") as f:
        text = f.read()

    var index = Dict[String, Int]()
    var groups = List[List[String]]()
    for line in text.split("\n"):
        var word = String(line.strip())
        if word.byte_length() == 0:
            continue
        var key = sorted_key(word)
        if key in index:
            var i = index[key]
            groups[i].append(word)
        else:
            index[key] = len(groups)
            var g = List[String]()
            g.append(word)
            groups.append(g^)

    if len(groups) == 0:
        print("No words found in the file.")
        return

    var count = 0
    for g in groups:
        if len(g) > count:
            count = len(g)

    for g in groups:
        if len(g) >= count:
            var out = String("[")
            for i in range(len(g)):
                if i > 0:
                    out += ", "
                out += repr(g[i])
            out += "]"
            print(out)
