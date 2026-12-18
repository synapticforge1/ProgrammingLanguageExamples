// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala is built with GLib only (no libxml2 binding), so the elements are written by hand with entity substitution.
string escape_text (string s) {
    return s.replace ("&", "&amp;").replace ("<", "&lt;").replace (">", "&gt;");
}

string escape_attribute (string s) {
    return escape_text (s).replace ("\"", "&quot;");
}

string characters_to_xml (string[] names, string[] remarks) {
    var xml = new StringBuilder ("<CharacterRemarks>\n");
    for (int i = 0; i < names.length; i++) {
        xml.append ("    <Character name=\"%s\">%s</Character>\n".printf (escape_attribute (names[i]), escape_text (remarks[i])));
    }
    xml.append ("</CharacterRemarks>");
    return xml.str;
}

void main () {
    string[] names = { "April", "Tam O'Shanter", "Emily" };
    string[] remarks = {
        "Bubbly: I'm > Tam and <= Emily",
        "Burns: \"When chapman billies leave the street ...\"",
        "Short & shrift"
    };
    print ("%s\n", characters_to_xml (names, remarks));
}
