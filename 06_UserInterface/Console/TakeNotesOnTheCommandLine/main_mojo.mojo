# Rosetta Code: Take notes on the command line - https://rosettacode.org/wiki/Take_notes_on_the_command_line
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# python = "3.14.*"
# /// end-conda-script
# Mojo's stdlib has no calendar or date formatting, so the time stamp for a new note comes from Python's datetime
# module (D79); reading and writing notes.txt is plain Mojo.
from std.python import Python
from std.sys import argv


def main() raises:
    var args = argv()
    if len(args) == 1:
        try:
            with open("notes.txt", "r") as f:
                print(f.read(), end="")
        except:
            pass
    else:
        var parts: List[String] = []
        for i in range(1, len(args)):
            parts.append(String(args[i]))
        var datetime = Python.import_module("datetime")
        var stamp = String(datetime.datetime.now().isoformat())
        with open("notes.txt", "a") as f:
            f.write(stamp + "\n\t" + " ".join(parts) + "\n")
