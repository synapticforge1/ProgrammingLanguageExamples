// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// nest form: a name and a (possibly empty) array of child nodes
class Node {
    public string name;
    public Node[] children = {};

    public Node (string name, Node[] kids = {}) {
        this.name = name;
        this.children = kids;
    }

    public void add (Node child) {
        children += child;
    }

    public bool same (Node o) {
        if (name != o.name || children.length != o.children.length) return false;
        for (int i = 0; i < children.length; i++)
            if (!children[i].same (o.children[i])) return false;
        return true;
    }
}

// indent form: an ordered list of (depth, name)
class Item {
    public int depth;
    public string name;
}

string spaces (int n) {
    var sb = new StringBuilder ();
    for (int i = 0; i < n; i++) sb.append_c (' ');
    return sb.str;
}

string join (string[] parts, string sep) {
    var sb = new StringBuilder ();
    for (int i = 0; i < parts.length; i++) {
        if (i > 0) sb.append (sep);
        sb.append (parts[i]);
    }
    return sb.str;
}

void to_indent (Node node, int depth, GenericArray<Item> flat) {
    var it = new Item ();
    it.depth = depth;
    it.name = node.name;
    flat.add (it);
    foreach (var child in node.children) to_indent (child, depth + 1, flat);
}

// Consumes the items at this depth from pos on, adding them (and their descendants) to parent.
void to_nest (GenericArray<Item> flat, ref int pos, int depth, Node parent) {
    while (pos < flat.length && flat[pos].depth == depth) {
        var child = new Node (flat[pos].name);
        pos++;
        parent.add (child);
        to_nest (flat, ref pos, depth + 1, child);
    }
}

// Python repr of a nest node: ('name', [child, ...])
string repr (Node n) {
    return "('%s', %s)".printf (n.name, repr_list (n.children));
}

string repr_list (Node[] kids) {
    string[] parts = {};
    foreach (var k in kids) parts += repr (k);
    return "[" + join (parts, ", ") + "]";
}

// pprint with width 25: break what does not fit
string pp (Node n, int indent, int allow) {
    string r = repr (n);
    if (r.length <= 25 - indent - allow) return r;
    return "('%s',\n".printf (n.name) + spaces (indent + 1) + pp_list (n.children, indent + 1, allow + 1) + ")";
}

string pp_list (Node[] kids, int indent, int allow) {
    string r = repr_list (kids);
    if (r.length <= 25 - indent - allow) return r;
    string[] parts = {};
    for (int i = 0; i < kids.length; i++)
        parts += pp (kids[i], indent + 1, i == kids.length - 1 ? allow + 1 : 1);
    return "[" + join (parts, ",\n" + spaces (indent + 1)) + "]";
}

string pp_indent (GenericArray<Item> flat) {
    string[] items = {};
    for (int i = 0; i < flat.length; i++) { var it = flat[i]; items += "(%d, '%s')".printf (it.depth, it.name); }
    string one = "[" + join (items, ", ") + "]";
    return one.length <= 25 ? one : "[" + join (items, ",\n ") + "]";
}

void main () {
    print ("Start Nest format:\n");
    var rocks = new Node ("rocks");
    rocks.add (new Node ("code"));
    rocks.add (new Node ("comparison"));
    rocks.add (new Node ("wiki"));
    var mocks = new Node ("mocks");
    mocks.add (new Node ("trolling"));
    var nest = new Node ("RosettaCode");
    nest.add (rocks);
    nest.add (mocks);
    print ("%s\n", pp (nest, 0, 0));

    print ("\n... To Indent format:\n");
    var as_ind = new GenericArray<Item> ();
    to_indent (nest, 0, as_ind);
    print ("%s\n", pp_indent (as_ind));

    print ("\n... To Nest format:\n");
    var root = new Node (as_ind[0].name);
    int pos = 1;
    to_nest (as_ind, ref pos, 1, root);
    print ("%s\n", pp (root, 0, 0));

    if (!nest.same (root)) print ("Whoops round-trip issues\n");
}
