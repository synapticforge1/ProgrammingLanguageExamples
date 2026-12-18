# Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# python = "3.14.*"
# /// end-conda-script
# The Mojo 1.2 standard library has no JSON module, so Python's json module is called through interop (D79).
from std.python import Python


def main() raises:
    var json = Python.import_module("json")
    var separators = Python.tuple(",", ":")

    var sample = Python.dict()
    sample["blue"] = Python.list(1, 2)
    sample["ocean"] = "water"
    print(json.dumps(sample, separators=separators))

    var data = json.loads('{ "foo": 1, "bar": [10, "apples"] }')
    print("foo =", data["foo"])
    print("bar =", json.dumps(data["bar"], separators=separators))
