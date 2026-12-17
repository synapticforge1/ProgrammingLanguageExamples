# Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def ordered(w: String) -> Bool:
    """True if the word w is ordered (empty and one-letter words are)."""
    var b = w.as_bytes()
    for i in range(1, len(b)):
        if b[i - 1] > b[i]:
            return False
    return True


def longest_ords(ws: List[String]) -> List[String]:
    """The longest ordered words in a given list, in list order."""
    var n = 0
    var xs = List[String]()
    for w in ws:
        var lng = w.byte_length()
        if ordered(w):
            if lng > n:
                n = lng
                xs = List[String]()
                xs.append(w)
            elif lng == n:
                xs.append(w)
    return xs^


def main() raises:
    var file_path = "rsc/unixdict.txt"
    try:
        var text: String
        with open(file_path, "r") as f:
            text = f.read()
        var words = List[String]()
        for p in text.split():
            words.append(String(p))
        print("\n".join(longest_ords(words)))
    except:
        print("Error: Could not find the file at", file_path)
