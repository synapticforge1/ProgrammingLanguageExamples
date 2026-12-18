# Rosetta Code: Null object - https://rosettacode.org/wiki/Null_object
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no null reference; the closest feature is Optional[T], whose empty value is None.


def main():
    var x: Optional[Int] = None
    if x is None:
        print("x is None")
    else:
        print("x is not None")
