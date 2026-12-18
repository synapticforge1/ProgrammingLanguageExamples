# Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def main() raises:
    with open("rsc/input.txt", "r") as f:
        var text = f.read()
        var lines = text.split("\n")
        for i in range(len(lines)):
            if i == len(lines) - 1 and lines[i] == "":
                break
            print(String(lines[i].strip()))
