# Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def makeList(separator: String) -> String:
    var counter = 1

    def makeItem(item: String) capturing -> String:
        var result = String(counter) + separator + item + "\n"
        counter += 1
        return result

    return makeItem("first") + makeItem("second") + makeItem("third")


def main():
    print(makeList(". "))
