# Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

def before(a: String, b: String) -> Bool:
    # longest first, ties broken by upper-cased text (like key=(-len, upper))
    var la = len(a.codepoints())
    var lb = len(b.codepoints())
    if la != lb:
        return la > lb
    return a.upper() < b.upper()

def main():
    var strings: List[String] = []
    for w in "Here are some sample strings to be sorted".split():
        strings.append(String(w))
    sort[stable=True](strings, cmp_fn=before)
    print(" ".join(strings))
