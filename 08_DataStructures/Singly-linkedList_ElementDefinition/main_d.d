// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

struct SLinkedNode(T) {
    T data;
    typeof(this)* next;
}

void show(N)(N* p) {
    for (; p !is null; p = p.next)
        write(p.data, p.next !is null ? " -> " : "\n");
}

void main() {
    alias SLinkedNode!int N;
    N* n = new N(1, new N(2, new N(3)));
    show(n);
    n.next.data = 20;       // the data member is mutable
    show(n);
    n.next = n.next.next;   // so is the link: unlink the middle element
    show(n);
}
