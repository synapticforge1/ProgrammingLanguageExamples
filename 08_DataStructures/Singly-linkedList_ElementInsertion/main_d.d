// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

struct SLinkedNode(T) {
    T data;
    typeof(this)* next;
}

void insertAfter(T)(SLinkedNode!T* listNode, SLinkedNode!T* newNode) {
    newNode.next = listNode.next;
    listNode.next = newNode;
}

void show(N)(N* p) {
    for (; p !is null; p = p.next)
        write(p.data, p.next !is null ? " -> " : "\n");
}

void main() {
    alias N = SLinkedNode!char;

    auto lh = new N('A', new N('B'));
    auto b = lh.next;
    auto c = new N('C');
    show(lh);

    // Inserts C after A, creating the (A C B) list:
    insertAfter(lh, c);
    show(lh);

    // Inserts D after B, at the end:
    insertAfter(b, new N('D'));
    show(lh);

    // The GC will collect the memory.
}
