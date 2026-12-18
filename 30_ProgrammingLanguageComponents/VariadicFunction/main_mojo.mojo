# Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: print_all takes a typed variadic pack (*things: String). Mojo has no call-site splat of a List
# (print_all(*args)), so the list is passed by a second variadic function that walks the List itself.


def print_all(*things: String):
    for x in things:
        print(x)


def print_list(things: List[String]):
    for x in things:
        print(x)


def main():
    print_all("Mary", "had", "a", "little", "lamb")
    var args: List[String] = ["Rosetta", "Code", "Is", "Awesome!"]
    print_list(args)
