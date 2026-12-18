# Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Mojo strings are always UTF-8, so the triangle is always printed.
from std.os import getenv
from std.sys import stderr


def main() raises:
    var loc = String("")
    var names: List[String] = ["LC_ALL", "LC_CTYPE", "LANG"]
    for n in names:
        var v = getenv(n)
        if v.byte_length() > 0:
            loc = v
            break
    if "UTF" not in loc.upper():
        print("Terminal can't handle UTF-8", file=stderr)
    print("△")
