// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and pprint layout: its generic Node struct and recursive string[] builder (treeIndent) now give the shared output. See ATTRIBUTION.md.
import std.stdio, std.conv, std.algorithm, std.array, std.string;

struct Node(T) { T value; Node!T*[] kids; }  // no kids: a leaf

alias N = Node!int;

N* leaf(int v) { return new N(v, null); }
N* branch(N*[] kids...) { return new N(0, kids.dup); }

string flat(const N* t) {
    if (t.kids.empty) return t.value.text;
    return "(" ~ t.kids.map!(k => flat(k)).join(", ") ~ ")";
}

// Lines of the pprint layout: "(" then the elements one per line, one column further in, then ")".
string[] treeIndent(const N* t) {
    if (t.kids.empty) return [t.value.text];
    string[] lines;
    foreach (i, k; t.kids) {
        auto sub = treeIndent(k);
        sub[0] = (i == 0 ? "(" : " ") ~ sub[0];
        foreach (ref s; sub[1 .. $]) s = " " ~ s;
        sub[$ - 1] ~= (i + 1 < t.kids.length) ? "," : ")";
        lines ~= sub;
    }
    return lines;
}

void main() {
    const trees = [
        branch(leaf(1), leaf(2), leaf(3), leaf(4), leaf(5), leaf(6), leaf(7), leaf(8)),
        branch(leaf(1), branch(branch(leaf(2), leaf(3)), branch(leaf(4), branch(leaf(5), branch(branch(leaf(6), leaf(7)), leaf(8)))))),
        branch(branch(branch(branch(leaf(1), leaf(2)), leaf(3)), leaf(4)), leaf(5), leaf(6), leaf(7), leaf(8)),
    ];
    foreach (t; trees) {
        writefln("\nTree %s can be pprint'd as:", flat(t));
        writefln("%-(%s\n%)", treeIndent(t));
    }
}
