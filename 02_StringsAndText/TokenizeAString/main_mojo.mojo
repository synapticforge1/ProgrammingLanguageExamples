# Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def main():
    var text = "Hello,How,Are,You,Today"
    var tokens: List[String] = []
    for piece in text.split(","):
        tokens.append(String(piece))
    print(".".join(tokens))
