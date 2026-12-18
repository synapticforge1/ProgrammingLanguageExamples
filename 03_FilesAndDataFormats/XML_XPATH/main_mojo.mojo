# Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# python = "3.14.*"
# /// end-conda-script
# The Mojo 1.2 standard library has no XML module, so Python's xml.etree.ElementTree is called through interop (D79).
from std.python import Python


def main() raises:
    var ET = Python.import_module("xml.etree.ElementTree")
    var root = ET.parse("rsc/test3.xml").getroot()

    # './/' searches the entire tree for the tag, not just the top level
    var first = root.find(".//item")
    print("For the first item :  upc =", String(first.get("upc")), "and stock =", String(first.get("stock")))

    print("\nThe prices of each item are : ", end="")
    for price in root.findall(".//price"):
        print(String(price.text), end="  ")
    print()

    print("\nThe names of each item are as follows :")
    for name in root.findall(".//name"):
        print("  " + String(name.text))
