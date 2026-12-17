# Rosetta Code: String concatenation - https://rosettacode.org/wiki/String_concatenation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def main():
    var s1 = String("hello")
    print(s1 + " world")

    var s2 = s1 + " world"
    print(s2)
