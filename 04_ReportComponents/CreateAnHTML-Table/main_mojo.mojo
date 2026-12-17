# Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# The random numbers are replaced by one fixed table so the output is deterministic.

def tag(name: String, txt: String, attr: String = "") -> String:
    return "<" + name + attr + ">" + txt + "</" + name + ">"


def main():
    var fixed: List[Int] = [4821, 7305, 1962, 9140, 2577, 6038, 3316, 8891, 5724,
                            7059, 1483, 9276, 2648, 6512, 3897]
    var next_index = 0

    var header_cells = String("")
    for name in String(",X,Y,Z").split(","):
        header_cells += tag("th", String(name))
    var header = tag("tr", header_cells) + "\n"

    var rows = String("")
    for i in range(1, 6):
        var cells = tag("td", String(i), ' style="font-weight: bold;"')
        for _ in range(3):
            cells += tag("td", String(fixed[next_index]))
            next_index += 1
        if i > 1:
            rows += "\n"
        rows += tag("tr", cells)

    print(tag("table", "\n" + header + rows + "\n"))
