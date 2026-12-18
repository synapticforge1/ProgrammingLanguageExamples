# Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import xml.etree.ElementTree as ET
import os

def main():
    # Use os.path.join for cross-platform compatibility
    cwd = os.path.dirname(os.path.abspath(__file__))
    file_path = os.path.join(cwd, "rsc", "test3.xml")

    if not os.path.exists(file_path):
        print(f"Error: {file_path} not found.")
        # Print directory contents to help you debug where the file actually is
        if os.path.exists(os.path.join(cwd, "rsc")):
            print(f"Contents of 'rsc' folder: {os.listdir(os.path.join(cwd, 'rsc'))}")
        return

    try:
        tree = ET.parse(file_path)
        root = tree.getroot()

        # './/' searches the entire tree for the tag, not just the top level
        first_item = root.find(".//item") 
        if first_item is not None:
            upc = first_item.get("upc")
            stock = first_item.get("stock")
            print(f"For the first item :  upc = {upc} and stock = {stock}")
        else:
            print("No <item> found in the XML.")

        # Find all prices anywhere in the document
        prices = root.findall(".//price")
        print("\nThe prices of each item are : ", end="")
        for price in prices:
            print(f"{price.text}  ", end="")
        print()

        # Find all names anywhere in the document
        names = root.findall(".//name")
        print("\nThe names of each item are as follows :")
        for name in names:
            print(f"  {name.text}")
            
    except ET.ParseError as e:
        print(f"Error parsing XML: {e}")

if __name__ == "__main__":
    main()