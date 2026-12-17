# Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def index_of(haystack: List[String], needle: String) -> Int:
    for i in range(len(haystack)):
        if haystack[i] == needle:
            return i
    return -1


def main():
    var haystack: List[String] = ["Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo"]
    var needles: List[String] = ["Washington", "Bush"]

    for needle in needles:
        var index = index_of(haystack, needle)
        if index == -1:
            print(needle + " is not in haystack")
        else:
            print(index, needle)
