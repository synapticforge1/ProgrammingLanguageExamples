// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3's standard library has no XML writer, so the elements are written by hand with entity substitution.
import std::io;

String[3] names = { "April", "Tam O'Shanter", "Emily" };
String[3] remarks = {
    "Bubbly: I'm > Tam and <= Emily",
    "Burns: \"When chapman billies leave the street ...\"",
    "Short & shrift"
};

// Print s with the XML entities substituted; quotes only inside attribute values.
fn void put_escaped(String s, bool in_attribute)
{
    foreach (c : s)
    {
        switch (c)
        {
            case '&': io::print("&amp;");
            case '<': io::print("&lt;");
            case '>': io::print("&gt;");
            case '"':
                if (in_attribute) { io::print("&quot;"); } else { io::print("\""); }
            default: io::printf("%c", c);
        }
    }
}

fn void main()
{
    io::printn("<CharacterRemarks>");
    foreach (i, name : names)
    {
        io::print("    <Character name=\"");
        put_escaped(name, true);
        io::print("\">");
        put_escaped(remarks[i], false);
        io::printn("</Character>");
    }
    io::printn("</CharacterRemarks>");
}
