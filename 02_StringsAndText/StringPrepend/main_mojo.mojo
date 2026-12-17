# Rosetta Code: String prepend - https://rosettacode.org/wiki/String_prepend
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def main():
    var s = String("12345678")
    s = "0" + s  # by concatenation
    print(s)
