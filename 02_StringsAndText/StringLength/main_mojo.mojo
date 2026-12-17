# Rosetta Code: String length - https://rosettacode.org/wiki/String_length
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def main():
    var words: List[String] = ["Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢"]
    for s in words:
        print(
            s + ": " + String(s.byte_length()) + " bytes, "
            + String(len(s.codepoints())) + " characters"
        )
