# Rosetta Code: Loop over multiple arrays simultaneously - https://rosettacode.org/wiki/Loop_over_multiple_arrays_simultaneously
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def main():
    var a: List[String] = ["a", "b", "c"]
    var b: List[String] = ["A", "B", "C"]
    var c: List[String] = ["1", "2", "3"]
    for i in range(len(a)):
        print(a[i] + b[i] + c[i])
