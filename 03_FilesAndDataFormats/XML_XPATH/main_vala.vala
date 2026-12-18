// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// GLib has no XPath; its MarkupParser (a SAX-style XML parser) collects the first item, the prices and the names.
string? first_upc;
string? first_stock;
bool seen_item = false;
bool in_price = false;
bool in_name = false;
string? current;
string[] prices;
string[] names;

void start_element (MarkupParseContext ctx, string element_name, string[] attr_names, string[] attr_values) throws MarkupError {
    if (element_name == "item" && !seen_item) {
        seen_item = true;
        for (int i = 0; i < attr_names.length; i++) {
            if (attr_names[i] == "upc") first_upc = attr_values[i];
            if (attr_names[i] == "stock") first_stock = attr_values[i];
        }
    }
    in_price = element_name == "price";
    in_name = element_name == "name";
    current = "";
}

void end_element (MarkupParseContext ctx, string element_name) throws MarkupError {
    if (element_name == "price") prices += current;
    if (element_name == "name") names += current;
    in_price = false;
    in_name = false;
}

void characters (MarkupParseContext ctx, string chars, size_t text_len) throws MarkupError {
    if (in_price || in_name) current += chars;
}

void main () {
    string contents;
    try {
        FileUtils.get_contents ("rsc/test3.xml", out contents);
        MarkupParser parser = { start_element, end_element, characters, null, null };
        var context = new MarkupParseContext (parser, 0, null, null);
        context.parse (contents, -1);
    } catch (Error e) {
        print ("Error parsing XML: %s\n", e.message);
        return;
    }

    // //item[1]
    print ("For the first item :  upc = %s and stock = %s\n", first_upc, first_stock);

    // //price/text()
    print ("\nThe prices of each item are : ");
    foreach (string p in prices) print ("%s  ", p);
    print ("\n");

    // //name
    print ("\nThe names of each item are as follows :\n");
    foreach (string n in names) print ("  %s\n", n);
}
