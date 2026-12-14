// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by format().
class Node {
    public bool leaf;
    public int val;
    public Node[] kids = {};

    public Node(bool leaf, int val) {
        this.leaf = leaf;
        this.val = val;
    }
}

// Python's to_tree: returns the index reached; node is the list built.
int to_tree(int[] x, int start, int depth, out Node node) {
    int index = start;
    var so_far = new Node(false, 0);
    while (index < x.length) {
        int t = x[index];
        if (t == depth) {
            so_far.kids += new Node(true, t);
        } else if (t > depth) {
            Node deeper;
            index = to_tree(x, index, depth + 1, out deeper);
            so_far.kids += deeper;
        } else {
            index -= 1;
            break;
        }
        index += 1;
    }
    node = so_far;
    return index;
}

string repr(Node n) {
    if (n.leaf) return n.val.to_string();
    var sb = new StringBuilder("[");
    for (int i = 0; i < n.kids.length; i++) {
        if (i > 0) sb.append(", ");
        sb.append(repr(n.kids[i]));
    }
    sb.append("]");
    return sb.str;
}

// pprint's _format with width 9
string format(Node n, int indent, int allow) {
    string r = repr(n);
    if (n.leaf || n.kids.length == 0 || r.length <= 9 - indent - allow) return r;
    var sb = new StringBuilder("[");
    for (int i = 0; i < n.kids.length; i++) {
        if (i > 0) sb.append(",\n" + string.nfill(indent + 1, ' '));
        sb.append(format(n.kids[i], indent + 1, i == n.kids.length - 1 ? allow + 1 : 1));
    }
    sb.append("]");
    return sb.str;
}

void show(int[] flat) {
    var flat_node = new Node(false, 0);
    foreach (int v in flat) flat_node.kids += new Node(true, v);
    Node nest;
    to_tree(flat, 0, 1, out nest);
    print("%s NESTS TO: %s\n", repr(flat_node), repr(nest));
    print(" OR %s\n\n", format(nest, 0, 0).replace("\n", "\n    "));
}

void main() {
    show({});
    show({1, 2, 4});
    show({3, 1, 3, 1});
    show({1, 2, 3, 1});
    show({3, 2, 1, 3});
    show({3, 3, 3, 1, 1, 3, 3, 3});
}
