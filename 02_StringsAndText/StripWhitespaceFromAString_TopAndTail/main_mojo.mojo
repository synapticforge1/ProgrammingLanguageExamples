# Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def show(s: String):
    print(repr(s))


def main():
    var s = " \t \r \n String with spaces  \t  \r  \n  "
    show(s)
    show(String(s.lstrip()))
    show(String(s.rstrip()))
    show(String(s.strip()))
