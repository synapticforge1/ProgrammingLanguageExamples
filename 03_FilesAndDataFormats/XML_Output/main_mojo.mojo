# Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# python = "3.14.*"
# /// end-conda-script
# Mojo 1.2 has no XML library: xml.etree.ElementTree and xml.dom.minidom are called through Python interop (D79).
from std.python import Python


def main() raises:
    var ET = Python.import_module("xml.etree.ElementTree")
    var minidom = Python.import_module("xml.dom.minidom")

    var names: List[String] = ["April", "Tam O'Shanter", "Emily"]
    var remarks: List[String] = [
        "Bubbly: I'm > Tam and <= Emily",
        'Burns: "When chapman billies leave the street ..."',
        "Short & shrift",
    ]

    var root = ET.Element("CharacterRemarks")
    for i in range(len(names)):
        var character = ET.SubElement(root, "Character")
        character.set("name", names[i])
        character.text = remarks[i]

    var xml_string = ET.tostring(root, encoding="unicode")
    var dom = minidom.parseString(xml_string)
    var pretty = String(dom.toprettyxml(indent="    "))
    # Remove the XML declaration (the first line)
    var first_newline = pretty.find("\n")
    var body = String(pretty[byte = first_newline + 1 :])
    print(String(body.strip()))
