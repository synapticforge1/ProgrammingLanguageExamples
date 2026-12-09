// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One fixed table of numbers (rows 1-5, columns X, Y, Z) instead of random values.
const int[,] DATA = {
    { 4821, 7305, 1962 }, { 9140, 2577, 6038 }, { 3316, 8891, 5724 },
    { 7059, 1483, 9276 }, { 2648, 6512, 3897 }
};

string tag (string name, string txt, string attr = "") {
    return "<%s%s>%s</%s>".printf (name, attr, txt, name);
}

void main () {
    var header = new StringBuilder ();
    foreach (var t in new string[] { "", "X", "Y", "Z" })
        header.append (tag ("th", t));
    var rows = new StringBuilder ();
    for (int i = 1; i <= 5; i++) {
        var cells = new StringBuilder (tag ("td", i.to_string (), " style=\"font-weight: bold;\""));
        for (int j = 0; j < 3; j++)
            cells.append (tag ("td", DATA[i - 1, j].to_string ()));
        if (i > 1) rows.append ("\n");
        rows.append (tag ("tr", cells.str));
    }
    print ("%s\n", tag ("table", "\n" + tag ("tr", header.str) + "\n" + rows.str + "\n"));
}
