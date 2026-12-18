// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the toolchain: the kxml library is not available and std.xml is gone from Phobos, so the elements are written by hand with entity substitution. See ATTRIBUTION.md.
import std.stdio;
import std.array : appender;
import std.string : replace;

string[][] characters =
        [["April","Bubbly: I'm > Tam and <= Emily"],
        ["Tam O'Shanter","Burns: \"When chapman billies leave the street ...\""],
        ["Emily","Short & shrift"]];

string escapeText(string s) {
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
}

string escapeAttribute(string s) {
        return escapeText(s).replace("\"", "&quot;");
}

string addChars(string[][] info) {
        auto xml = appender!string();
        xml.put("<CharacterRemarks>\n");
        foreach(set; info) {
                xml.put("    <Character name=\"" ~ escapeAttribute(set[0]) ~ "\">" ~ escapeText(set[1]) ~ "</Character>\n");
        }
        xml.put("</CharacterRemarks>");
        return xml.data;
}

void main() {
        writeln(addChars(characters));
}
