# Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo 1.2 has no regular expression library, so the two patterns are done by hand:
# the pattern "string$" is String.endswith, and the literal pattern " a " is String.replace.

def main():
    var text: String = "This is a string"

    if text.endswith("string"):
        print("Ends with string.")

    text = text.replace(" a ", " another ")
    print(text)
