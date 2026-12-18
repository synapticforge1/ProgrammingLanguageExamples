# Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.os import listdir


def main() raises:
    var names = listdir(".")
    sort(names)
    print("\n".join(names))
