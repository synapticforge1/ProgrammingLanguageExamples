# Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo reflection: std.reflection.source_location() gives the file, line and column of the call site (at compile
# time). Mojo 1.2 has no way to get a function's source text, so the program also reads its own source file,
# main_mojo.mojo, finds the definition of some_func and prints its text (D73).
from std.reflection import source_location


def some_func():
    print("some_func called")


def main() raises:
    var here = source_location()
    var name = String(here.file_name())
    var base = String(name[byte = name.rfind("/") + 1 : name.byte_length()])
    print("Function :", "some_func")
    print("File     :", base)
    print("Called at line:", here.line())
    var text: String
    with open(base, "r") as f:
        text = f.read()
    var n = 0
    var found = False
    for line in text.split("\n"):
        n += 1
        if not found and line.startswith("def some_func("):
            found = True
            print("Line     :", n)
            print("Source   :")
        if found:
            print(line)
            if line.startswith("    print"):
                break
    some_func()
