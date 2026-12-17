# Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def strip_chars(s: String, r: String) -> String:
    var out = String()
    for ch in s.codepoints():
        var c = String(ch)
        if c not in r:
            out += c
    return out


def main():
    print(strip_chars("She was a soul stripper. She took my heart!", "aei"))
