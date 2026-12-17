# Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def main() raises:
    var s: List[String] = [
        "lions, tigers, and",
        "bears, oh my!",
        '(from the "Wizard of OZ")',
    ]
    print("Before: x = {}; y = {}; z = {}".format(s[0], s[1], s[2]))
    sort(s)
    print("After:  x = {}; y = {}; z = {}".format(s[0], s[1], s[2]))

    var n: List[Int] = [77444, -12, 0]
    print("Before: x = {}; y = {}; z = {}".format(n[0], n[1], n[2]))
    sort(n)
    print("After:  x = {}; y = {}; z = {}".format(n[0], n[1], n[2]))
