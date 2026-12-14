// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
struct SLinkedNode(T) {
    T data;
    typeof(this)* next;
}

void main() {
    import std.stdio;

    alias N = SLinkedNode!string;
    auto lh = new N("big", new N("fjords", new N("vex", new N("quick", new N("waltz", new N("nymph"))))));

    for (auto p = lh; p; p = p.next)
        write(p.data, p.next ? " -> " : "");
    writeln();
}
