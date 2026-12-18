# Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def main() raises:
    try:
        var text: String
        with open("rsc/input.txt", "r") as reader:
            text = reader.read()
        # codepoints() yields one Unicode character (code point) at a time
        for c in text.codepoints():
            print(String(c))
    except e:
        print("An error occurred:", e)
