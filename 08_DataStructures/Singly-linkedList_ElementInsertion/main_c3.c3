// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Link
{
    Link* next;
    char data;
}

fn void insert_append(Link* anchor, Link* newlink)
{
    newlink.next = anchor.next;
    anchor.next = newlink;
}

fn void show(Link* p)
{
    for (; p != null; p = p.next)
    {
        io::printf("%c", p.data);
        if (p.next != null)
        {
            io::print(" -> ");
        }
    }
    io::printn("");
}

fn void main()
{
    Link a = { null, 'A' };
    Link b = { null, 'B' };
    Link c = { null, 'C' };
    Link d = { null, 'D' };
    insert_append(&a, &b);   // A -> B
    show(&a);
    insert_append(&a, &c);   // A -> C -> B
    show(&a);
    insert_append(&b, &d);   // A -> C -> B -> D
    show(&a);
}
