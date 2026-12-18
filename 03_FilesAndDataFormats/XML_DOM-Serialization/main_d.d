// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the current Phobos (std.xml was removed, so a small hand-written DOM serializer replaces it). See ATTRIBUTION.md.
module xmltest;

import std.stdio;
import std.array : replicate;

// A minimal DOM: an element has a name, either text or child elements.
class Node {
    string name, text;
    Node[] children;
    this(string name, string text = "") { this.name = name; this.text = text; }
    void appendChild(Node c) { children ~= c; }
}

// Pretty-print like Python's minidom: text-only elements stay on one line.
void serialize(Node n, int depth, ref string[] outLines) {
    string pad = " ".replicate(4 * depth);
    if (n.children.length == 0) {
        outLines ~= pad ~ "<" ~ n.name ~ ">" ~ n.text ~ "</" ~ n.name ~ ">";
        return;
    }
    outLines ~= pad ~ "<" ~ n.name ~ ">";
    foreach (c; n.children) serialize(c, depth + 1, outLines);
    outLines ~= pad ~ "</" ~ n.name ~ ">";
}

void main() {
    auto root = new Node("root");
    root.appendChild(new Node("element", "Some text here"));
    string[] lines;
    serialize(root, 0, lines);
    writeln(`<?xml version="1.0" ?>`);
    foreach (l; lines) writeln(l);
}
