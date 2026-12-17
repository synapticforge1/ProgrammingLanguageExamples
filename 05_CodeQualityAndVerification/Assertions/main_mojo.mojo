# Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.testing import assert_equal


def main() raises:
    var x = 42
    assert_equal(x, 42)
    print("Assertion passed: the value is 42")
    # assert_equal(x, 5)  -> raises an error and stops the program
