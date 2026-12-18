# Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# python = "3.14.*"
# /// end-conda-script
# The Mojo 1.2 standard library has no XML module, so Python's xml.etree and xml.dom.minidom are called through interop (D79).
from std.python import Python


def main() raises:
    var et = Python.import_module("xml.etree.ElementTree")
    var minidom = Python.import_module("xml.dom.minidom")

    # Create a new XML document
    var root = et.Element("root")
    var first_element = et.SubElement(root, "element")
    first_element.text = "Some text here"

    # Convert the tree to a string, then pretty print it
    var xml_string = et.tostring(root, encoding="unicode")
    var dom = minidom.parseString(xml_string)
    var pretty_xml = String(dom.toprettyxml(indent="    "))
    print(pretty_xml.strip())
