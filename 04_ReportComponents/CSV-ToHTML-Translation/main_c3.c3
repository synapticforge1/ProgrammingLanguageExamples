// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

const String INPUT =
    "Character,Speech\n"
    "The multitude,The messiah! Show us the messiah!\n"
    "Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>\n"
    "The multitude,Who are you?\n"
    "Brians mother,I'm his mother; that's who!\n"
    "The multitude,Behold his mother! Behold his mother!";

// print s with <, > and & escaped
fn void esc(String s)
{
    foreach (ch : s)
    {
        switch (ch)
        {
            case '<': io::print("&lt;");
            case '>': io::print("&gt;");
            case '&': io::print("&amp;");
            default: io::printf("%c", ch);
        }
    }
}

fn void main()
{
    io::print("<TABLE border=\"1\" summary=\"csv2html extra program output\">\n");
    io::print("  <THEAD bgcolor=\"yellow\">\n");
    int rownum = 0;
    foreach (line : INPUT.tsplit("\n"))
    {
        String tag = rownum == 0 ? "TH" : "TD";
        if (rownum == 1) io::print("  </THEAD>\n  <TBODY bgcolor=\"orange\">\n");
        io::print("    <TR>\n");
        foreach (cell : line.tsplit(","))
        {
            io::printf("      <%s>", tag);
            esc(cell);
            io::printf("</%s>\n", tag);
        }
        io::print("    </TR>\n");
        rownum++;
    }
    io::print("  </TBODY>\n</TABLE>\n");
}
