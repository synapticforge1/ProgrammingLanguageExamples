# Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from csv import DictReader
from xml.etree import ElementTree as ET
from xml.dom import minidom  # Added for pretty-printing

def csv2html_robust(txt, header=True, attr=None):
    if attr is None:
        attr = {}
        
    reader = DictReader(txt.split('\n'))

    table = ET.Element("TABLE", **attr.get('TABLE', {}))
    thead_tr = ET.SubElement(
        ET.SubElement(table, "THEAD", **attr.get('THEAD', {})),
        "TR")
    tbody = ET.SubElement(table, "TBODY", **attr.get('TBODY', {}))

    if header:
        for name in reader.fieldnames:
            ET.SubElement(thead_tr, "TH").text = name # Changed to TH for better HTML semantics

    for row in reader:
        tr_elem = ET.SubElement(tbody, "TR", **attr.get('TR', {}))
        for field in reader.fieldnames:
            td_elem = ET.SubElement(tr_elem, "TD", **attr.get('TD', {}))
            td_elem.text = row[field]

    # Convert the ElementTree to a string
    raw_string = ET.tostring(table, 'utf-8')
    
    # Use minidom to parse the string and re-format with indents
    reparsed = minidom.parseString(raw_string)
    return reparsed.documentElement.toprettyxml(indent="  ")

if __name__=="__main__":
    csvtxt = '''Character,Speech
The multitude,The messiah! Show us the messiah!
Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>
The multitude,Who are you?
Brians mother,I'm his mother; that's who!
The multitude,Behold his mother! Behold his mother!'''

    htmltxt = csv2html_robust(csvtxt, True, {
        'TABLE': {'border': "1", 'summary': "csv2html extra program output"},
        'THEAD': {'bgcolor': "yellow"},
        'TBODY': {'bgcolor': "orange"}
    })

    print(htmltxt)