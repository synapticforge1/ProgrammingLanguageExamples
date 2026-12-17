# Rosetta Code: Array length - https://rosettacode.org/wiki/Array_length
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def main():
    var array: List[String] = ["foo", "bar", "baz", "biff"]
    print("the array has", len(array), "elements")
