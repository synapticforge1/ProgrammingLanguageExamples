# Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def main() raises:
    with open("rsc/input.txt", "r") as file:
        print(file.read())
