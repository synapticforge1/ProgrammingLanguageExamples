// Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
// Transliterated from main_py.py (Rosetta Code has no Vala solution), using GLib's GMarkup parser (GLib only, no libxml2). Task text: GFDL 1.3. See ATTRIBUTION.md.
const string XML_TEXT = """
<Students>
    <Student Name="April" Gender="F" DateOfBirth="1989-01-02" />
    <Student Name="Bob" Gender="M"  DateOfBirth="1990-03-04" />
    <Student Name="Chad" Gender="M"  DateOfBirth="1991-05-06" />
    <Student Name="Dave" Gender="M"  DateOfBirth="1992-07-08">
        <Pet Type="dog" Name="Rover" />
    </Student>
    <Student DateOfBirth="1993-09-10" Gender="F" Name="&#x00C9;mily" />
</Students>
""";

void start_element (MarkupParseContext context, string element_name,
                    string[] attribute_names, string[] attribute_values) throws MarkupError {
    if (element_name == "Student") {
        for (int i = 0; i < attribute_names.length; i++) {
            if (attribute_names[i] == "Name") {
                print ("%s\n", attribute_values[i]);
            }
        }
    }
}

void main () {
    MarkupParser parser = { start_element, null, null, null, null };
    var context = new MarkupParseContext (parser, 0, null, null);
    try {
        context.parse (XML_TEXT, -1);
        context.end_parse ();
    } catch (MarkupError e) {
        print ("parse error: %s\n", e.message);
    }
}
