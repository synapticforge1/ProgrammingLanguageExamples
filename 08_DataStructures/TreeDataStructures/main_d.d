// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.array : array, join, replicate;
import std.algorithm : map;
import std.conv : to;

// nest form: a name and a (possibly empty) list of child nodes
class Node {
    string name;
    Node[] children;

    this(string name, Node[] kids...) {
        this.name = name;
        this.children = kids.dup;
    }

    bool same(Node o) {
        if (name != o.name || children.length != o.children.length) return false;
        foreach (i, c; children)
            if (!c.same(o.children[i])) return false;
        return true;
    }
}

// indent form: an ordered list of (depth, name)
struct Item {
    int depth;
    string name;
}

void toIndent(Node node, int depth, ref Item[] flat) {
    flat ~= Item(depth, node.name);
    foreach (child; node.children) toIndent(child, depth + 1, flat);
}

// Consumes the items at this depth from pos on, adding them (and their descendants) to parent.
void toNest(Item[] flat, ref size_t pos, int depth, Node parent) {
    while (pos < flat.length && flat[pos].depth == depth) {
        auto child = new Node(flat[pos].name);
        pos++;
        parent.children ~= child;
        toNest(flat, pos, depth + 1, child);
    }
}

// Python repr of a nest node: ('name', [child, ...])
string repr(Node n) {
    return "('" ~ n.name ~ "', " ~ reprList(n.children) ~ ")";
}

string reprList(Node[] kids) {
    return "[" ~ kids.map!(repr).join(", ") ~ "]";
}

// pprint with width 25: break what does not fit
string pp(Node n, int indent, int allow) {
    string r = repr(n);
    if (r.length <= 25 - indent - allow) return r;
    return "('" ~ n.name ~ "',\n" ~ " ".replicate(indent + 1) ~ ppList(n.children, indent + 1, allow + 1) ~ ")";
}

string ppList(Node[] kids, int indent, int allow) {
    string r = reprList(kids);
    if (r.length <= 25 - indent - allow) return r;
    string[] parts;
    foreach (i, k; kids)
        parts ~= pp(k, indent + 1, i == kids.length - 1 ? allow + 1 : 1);
    return "[" ~ parts.join(",\n" ~ " ".replicate(indent + 1)) ~ "]";
}

string ppIndent(Item[] flat) {
    string[] items;
    foreach (it; flat) items ~= "(" ~ it.depth.to!string ~ ", '" ~ it.name ~ "')";
    string one = "[" ~ items.join(", ") ~ "]";
    return one.length <= 25 ? one : "[" ~ items.join(",\n ") ~ "]";
}

void main() {
    writeln("Start Nest format:");
    auto nest = new Node("RosettaCode",
        new Node("rocks", new Node("code"), new Node("comparison"), new Node("wiki")),
        new Node("mocks", new Node("trolling")));
    writeln(pp(nest, 0, 0));

    writeln("\n... To Indent format:");
    Item[] asInd;
    toIndent(nest, 0, asInd);
    writeln(ppIndent(asInd));

    writeln("\n... To Nest format:");
    auto root = new Node(asInd[0].name);
    size_t pos = 1;
    toNest(asInd, pos, 1, root);
    writeln(pp(root, 0, 0));

    if (!nest.same(root)) writeln("Whoops round-trip issues");
}
