// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (header row in THEAD, indented output). See ATTRIBUTION.md.
void main() {
    import std.stdio;

    immutable input =
        "Character,Speech\n" ~
        "The multitude,The messiah! Show us the messiah!\n" ~
        "Brians mother,<angry>Now you listen here! He's not the messiah; " ~
            "he's a very naughty boy! Now go away!</angry>\n" ~
        "The multitude,Who are you?\n" ~
        "Brians mother,I'm his mother; that's who!\n" ~
        "The multitude,Behold his mother! Behold his mother!";

    "<TABLE border=\"1\" summary=\"csv2html extra program output\">\n".write;
    "  <THEAD bgcolor=\"yellow\">\n    <TR>\n      <TH>".write;

    bool theadDone = false;

    foreach (immutable c; input) {
        switch(c) {
            case '\n':
                if (theadDone) {
                    "</TD>\n    </TR>\n    <TR>\n      <TD>".write;
                } else {
                    "</TH>\n    </TR>\n  </THEAD>\n  <TBODY bgcolor=\"orange\">\n    <TR>\n      <TD>".write;
                    theadDone = true;
                }
                break;
            case ',':
                (theadDone ? "</TD>\n      <TD>" : "</TH>\n      <TH>").write;
                break;
            case '<':  "&lt;".write;      break;
            case '>':  "&gt;".write;      break;
            case '&':  "&amp;".write;     break;
            default:   c.write;           break;
        }
    }

    "</TD>\n    </TR>\n  </TBODY>\n</TABLE>\n".write;
}
