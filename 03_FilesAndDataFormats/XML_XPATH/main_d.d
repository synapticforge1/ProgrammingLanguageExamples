// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Transliterated from main_py.py (the Rosetta Code D solution needs the kxml package, which is not standard). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Phobos no longer has std.xml, so a small hand-written tag search (plain elements and attributes only) stands in
// for the three XPath queries.
import std.stdio;
import std.file : readText;
import std.string : indexOf;

string doc;

// Every start tag of an element called `tag`, in document order (the XPath //tag): the offset of its '<'.
size_t[] findAll(string tag) {
    size_t[] found;
    for (ptrdiff_t p = doc.indexOf('<'); p != -1; p = doc.indexOf('<', p + 1)) {
        size_t e = p + 1 + tag.length;
        if (e < doc.length && doc[p + 1 .. e] == tag && " >/\n\t\r".indexOf(doc[e]) != -1) found ~= p;
    }
    return found;
}

// The value of attribute `name` in the start tag at `open`.
string attribute(size_t open, string name) {
    auto end = doc.indexOf('>', open);
    string key = " " ~ name ~ "=\"";
    auto a = doc.indexOf(key, open);
    if (a == -1 || a > end) return "";
    size_t from = a + key.length;
    return doc[from .. doc.indexOf('"', from)];
}

// The text between the start tag at `open` and the next '<' (the text() of a leaf element).
string innerText(size_t open) {
    size_t from = doc.indexOf('>', open) + 1;
    return doc[from .. doc.indexOf('<', from)];
}

void main() {
    doc = readText("rsc/test3.xml");

    // //item[1]: the first item
    auto item = findAll("item")[0];
    writefln("For the first item :  upc = %s and stock = %s", attribute(item, "upc"), attribute(item, "stock"));

    // //price/text()
    write("\nThe prices of each item are : ");
    foreach (p; findAll("price")) write(innerText(p), "  ");
    writeln();

    // //name
    writeln("\nThe names of each item are as follows :");
    foreach (n; findAll("name")) writeln("  ", innerText(n));
}
