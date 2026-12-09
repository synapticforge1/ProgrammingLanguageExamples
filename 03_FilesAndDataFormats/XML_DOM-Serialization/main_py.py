import xml.dom.minidom
import xml.etree.ElementTree as ET

def main():
    # Create a new XML document
    root = ET.Element("root")
    
    # Create the first element
    first_element = ET.SubElement(root, "element")
    first_element.text = "Some text here"
    
    # Create an ElementTree object
    tree = ET.ElementTree(root)
    
    # Convert the ElementTree to a string
    xml_string = ET.tostring(root, encoding="unicode")
    
    # Pretty print the XML
    dom = xml.dom.minidom.parseString(xml_string)
    pretty_xml = dom.toprettyxml(indent="    ")
    
    print(pretty_xml)

if __name__ == "__main__":
    main()

