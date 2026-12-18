# Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Interactive session (D54): the Python REPL session is
#    >>> def f(string1, string2, separator):
#    ...     return separator.join([string1, "", string2])
#    >>> f("Rosetta", "Code", ":")
#    'Rosetta::Code'
# This program runs the same definition and call as a file.


def f(string1: String, string2: String, separator: String) -> String:
    var parts: List[String] = [string1, "", string2]
    return separator.join(parts)


def main():
    print(f("Rosetta", "Code", ":"))
