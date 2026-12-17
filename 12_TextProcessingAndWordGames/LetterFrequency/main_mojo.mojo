# Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

def count_letters(text: String) -> List[Int]:
    var results = List[Int]()
    for _ in range(26):
        results.append(0)
    var lowered = text.lower()
    for b in lowered.as_bytes():
        var c = Int(b)
        if c >= 97 and c <= 122:
            results[c - 97] += 1
    return results^


def main() raises:
    var text: String
    with open("rsc/unixdict.txt", "r") as f:
        text = f.read()
    var counts = count_letters(text)
    for i in range(26):
        print(chr(i + 97) + "=" + String(counts[i]))
