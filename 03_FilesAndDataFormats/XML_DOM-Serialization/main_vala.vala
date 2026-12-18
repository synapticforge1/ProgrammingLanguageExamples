// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala is built with GLib only (no libxml2 binding), so a small hand-written DOM and serializer are used.

// A minimal DOM: an element has a name, text and child elements.
class Node : Object {
    public string name;
    public string text;
    public Node[] children = {};

    public Node (string name, string text = "") {
        this.name = name;
        this.text = text;
    }

    public void append_child (Node c) {
        children += c;
    }
}

// Pretty-print like Python's minidom: text-only elements stay on one line.
void serialize (Node n, int depth) {
    string pad = "";
    for (int i = 0; i < 4 * depth; i++) {
        pad += " ";
    }
    if (n.children.length == 0) {
        print ("%s<%s>%s</%s>\n", pad, n.name, n.text, n.name);
        return;
    }
    print ("%s<%s>\n", pad, n.name);
    foreach (var c in n.children) {
        serialize (c, depth + 1);
    }
    print ("%s</%s>\n", pad, n.name);
}

void main () {
    var root = new Node ("root");
    root.append_child (new Node ("element", "Some text here"));

    print ("<?xml version=\"1.0\" ?>\n");
    serialize (root, 0);
}
