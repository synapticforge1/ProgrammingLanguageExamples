# Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# The program works on ASCII words, so byte slices are character slices.


def tail(s: String) -> String:
    return String(s[byte=1:])


def init(s: String) -> String:
    return String(s[byte=0 : s.byte_length() - 1])


def main() raises:
    var words: List[String] = ["knights", "socks", "brooms"]
    # one row per function, as in the Python version, transposed for printing
    var rows = List[List[String]]()
    var tails = List[String]()
    var inits = List[String]()
    var both = List[String]()
    for w in words:
        tails.append(tail(w))
        inits.append(init(w))
        both.append(init(tail(w)))
    rows.append(tails.copy())
    rows.append(inits.copy())
    rows.append(both.copy())
    for i in range(len(words)):
        print(
            "['" + rows[0][i] + "', '" + rows[1][i] + "', '" + rows[2][i] + "']"
        )
