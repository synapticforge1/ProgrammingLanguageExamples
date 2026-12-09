// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string escape (string s) {
    var sb = new StringBuilder ();
    for (int i = 0; i < s.length; i++) {
        char c = s[i];
        switch (c) {
        case '<': sb.append ("&lt;"); break;
        case '>': sb.append ("&gt;"); break;
        case '&': sb.append ("&amp;"); break;
        default: sb.append_c (c); break;
        }
    }
    return sb.str;
}

void main () {
    string csv = "Character,Speech\n"
        + "The multitude,The messiah! Show us the messiah!\n"
        + "Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>\n"
        + "The multitude,Who are you?\n"
        + "Brians mother,I'm his mother; that's who!\n"
        + "The multitude,Behold his mother! Behold his mother!";

    var sb = new StringBuilder ();
    sb.append ("<TABLE border=\"1\" summary=\"csv2html extra program output\">\n  <THEAD bgcolor=\"yellow\">\n");
    string[] lines = csv.split ("\n");
    for (int n = 0; n < lines.length; n++) {
        string tag = n == 0 ? "TH" : "TD";
        if (n == 1) sb.append ("  </THEAD>\n  <TBODY bgcolor=\"orange\">\n");
        sb.append ("    <TR>\n");
        foreach (string cell in lines[n].split (",")) {
            sb.append ("      <" + tag + ">" + escape (cell) + "</" + tag + ">\n");
        }
        sb.append ("    </TR>\n");
    }
    sb.append ("  </TBODY>\n</TABLE>\n");
    print ("%s", sb.str);
}
