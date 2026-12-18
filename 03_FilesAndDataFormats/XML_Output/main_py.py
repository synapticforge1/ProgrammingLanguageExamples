# Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import xml.dom.minidom
import xml.etree.ElementTree as ET

def main():
    names = ["April", "Tam O'Shanter", "Emily"]

    remarks = [
        "Bubbly: I'm > Tam and <= Emily",
        "Burns: \"When chapman billies leave the street ...\"",
        "Short & shrift"
    ]

    root = ET.Element("CharacterRemarks")

    for name, remark in zip(names, remarks):
        character = ET.SubElement(root, "Character")
        character.set("name", name)
        character.text = remark

    xml_string = ET.tostring(root, encoding="unicode")
    dom = xml.dom.minidom.parseString(xml_string)
    pretty_xml = dom.toprettyxml(indent="    ")
    
    # Remove XML declaration
    pretty_xml = '\n'.join(pretty_xml.split('\n')[1:])
    
    print(pretty_xml.strip())

if __name__ == "__main__":
    main()

