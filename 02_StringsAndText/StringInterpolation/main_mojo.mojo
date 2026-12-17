# Rosetta Code: String interpolation (included) - https://rosettacode.org/wiki/String_interpolation_(included)
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Python's % operator becomes String.format with a {} placeholder.
def main() raises:
    var original = "Mary had a {} lamb."
    var extra = "little"
    print(original.format(extra))
    # Mary had a little lamb.
