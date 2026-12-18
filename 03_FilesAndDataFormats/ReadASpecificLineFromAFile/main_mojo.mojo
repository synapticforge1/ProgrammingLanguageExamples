# Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def main() raises:
    var text: String
    try:
        with open("rsc/input.txt", "r") as f:
            text = f.read()
    except:
        print("File 'input.txt' not found.")
        return
    # lines as Python's readlines() counts them: empty lines count, a final newline adds none
    var parts = text.split("\n")
    var count = len(parts)
    if count > 0 and parts[count - 1] == "":
        count -= 1
    if count < 7:
        print("There are only", count, "lines in the file")
    else:
        var line7 = String(parts[6].strip())
        if line7 == "":
            print("The seventh line is empty")
        else:
            print("The seventh line is :", line7)
