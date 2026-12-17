# Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# The CSV is split on commas by hand (the data has no quoted fields) and the HTML is written by hand, with the same escaping as the Python version.


def escape(text: String) -> String:
    var out = String()
    for ch in text.codepoints():
        var s = String(ch)
        if s == "&":
            out += "&amp;"
        elif s == "<":
            out += "&lt;"
        elif s == ">":
            out += "&gt;"
        else:
            out += s
    return out


def open_tag(name: String, attrs: List[List[String]]) -> String:
    var out = "<" + name
    for pair in attrs:
        out += " " + pair[0] + '="' + escape(pair[1]) + '"'
    return out + ">"


def csv2html_robust(
    txt: String,
    header: Bool,
    table_attr: List[List[String]],
    thead_attr: List[List[String]],
    tbody_attr: List[List[String]],
) -> String:
    var lines = txt.split("\n")
    var out = open_tag("TABLE", table_attr) + "\n"
    out += "  " + open_tag("THEAD", thead_attr) + "\n"
    out += "    <TR>\n"
    if header:
        for name in lines[0].split(","):
            out += "      <TH>" + escape(String(name)) + "</TH>\n"
    out += "    </TR>\n"
    out += "  </THEAD>\n"
    out += "  " + open_tag("TBODY", tbody_attr) + "\n"
    for i in range(1, len(lines)):
        out += "    <TR>\n"
        for field in lines[i].split(","):
            out += "      <TD>" + escape(String(field)) + "</TD>\n"
        out += "    </TR>\n"
    out += "  </TBODY>\n"
    out += "</TABLE>"
    return out


def main() raises:
    var csvtxt = String(
        "Character,Speech\n"
        "The multitude,The messiah! Show us the messiah!\n"
        "Brians mother,<angry>Now you listen here! He's not the messiah; he's"
        " a very naughty boy! Now go away!</angry>\n"
        "The multitude,Who are you?\n"
        "Brians mother,I'm his mother; that's who!\n"
        "The multitude,Behold his mother! Behold his mother!"
    )
    var table_attr = List[List[String]]()
    table_attr.append(["border", "1"])
    table_attr.append(["summary", "csv2html extra program output"])
    var thead_attr = List[List[String]]()
    thead_attr.append(["bgcolor", "yellow"])
    var tbody_attr = List[List[String]]()
    tbody_attr.append(["bgcolor", "orange"])
    print(csv2html_robust(csvtxt, True, table_attr, thead_attr, tbody_attr))
