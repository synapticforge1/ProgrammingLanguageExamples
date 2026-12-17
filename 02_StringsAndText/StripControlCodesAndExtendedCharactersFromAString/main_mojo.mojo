# Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def strip_ctl(s: String) -> String:
    var out = String()
    for c in s.codepoints():
        var n = Int(c.to_u32())
        if n > 31 and n != 127:
            out += String(c)
    return out


def strip_all(s: String) -> String:
    var out = String()
    for c in s.codepoints():
        var n = Int(c.to_u32())
        if n > 31 and n < 127:
            out += String(c)
    return out


def main():
    var s = "\x08a\x00b\n\rc\x0cd\u00c3"
    print(strip_ctl(s))
    print(strip_all(s))
