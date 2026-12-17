# Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def main():
    var array: List[Int] = []
    array.append(1)
    array.append(3)
    array[0] = 2
    print(array[0])
