# Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: written as a plain loop instead of the Python reduce/lambda chain; the output is the same.


def tokenize(sep: String, esc: String, s: String) -> List[String]:
    var out: List[String] = []
    var cur = String("")
    var escaped = False
    for cp in s.codepoints():
        var ch = String(cp)
        if escaped:
            cur += ch
            escaped = False
        elif ch == esc:
            escaped = True
        elif ch == sep:
            out.append(cur)
            cur = String("")
        else:
            cur += ch
    out.append(cur)
    return out^


def main() raises:
    var toks = tokenize("|", "^", "one^|uno||three^^^^|four^^^|^cuatro|")
    var line = String("[")
    for i in range(len(toks)):
        if i > 0:
            line += ", "
        line += repr(toks[i])
    line += "]"
    print(line)
