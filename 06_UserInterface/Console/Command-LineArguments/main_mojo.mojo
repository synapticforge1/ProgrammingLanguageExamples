# Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.sys import argv


def main():
    var args = argv()
    # Skip the first argument, which is the script name
    for i in range(1, len(args)):
        print(t"argument #{i - 1} is {args[i]}")
