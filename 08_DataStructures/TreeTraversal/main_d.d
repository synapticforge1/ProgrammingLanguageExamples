// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.array, std.conv;

const struct Node(T) {
    T v;
    Node* l, r;
}

T[] preOrder(T)(in Node!T* t) pure nothrow {
    return t ? t.v ~ preOrder(t.l) ~ preOrder(t.r) : [];
}

T[] inOrder(T)(in Node!T* t) pure nothrow {
    return t ? inOrder(t.l) ~ t.v ~ inOrder(t.r) : [];
}

T[] postOrder(T)(in Node!T* t) pure nothrow {
    return t ? postOrder(t.l) ~ postOrder(t.r) ~ t.v : [];
}

// right, left, node
T[] reversePreOrder(T)(in Node!T* t) pure nothrow {
    return t ? reversePreOrder(t.r) ~ reversePreOrder(t.l) ~ t.v : [];
}

T[] levelOrder(T)(in Node!T* t) pure nothrow {
    static T[] loop(in Node!T*[] a) pure nothrow {
        if (!a.length) return [];
        if (!a[0]) return loop(a[1 .. $]);
        return a[0].v ~ loop(a[1 .. $] ~ [a[0].l, a[0].r]);
    }
    return loop([t]);
}

// level order, read backwards
T[] bottomUpOrder(T)(in Node!T* t) pure nothrow {
    auto a = levelOrder(t);
    T[] r;
    foreach_reverse (x; a) r ~= x;
    return r;
}

void show(string label, int[] a) {
    writeln(label, " ", a.map!(to!string).join(" "));
}

void main() {
    alias N = Node!int;
    auto tree = new N(1,
                     new N(2,
                          new N(4,
                               new N(7)),
                          new N(5)),
                     new N(3,
                          new N(6,
                               new N(8),
                               new N(9))));

    show("  preorder:", preOrder(tree));
    show("   inorder:", inOrder(tree));
    show(" postorder:", postOrder(tree));
    show("levelorder:", levelOrder(tree));
    writeln();
    writeln("The generalisation of function dfs allows:");
    show("    reverse_preorder:", reversePreOrder(tree));
    writeln("The generalisation of function ls allows:");
    show("     bottom_up_order:", bottomUpOrder(tree));
}
