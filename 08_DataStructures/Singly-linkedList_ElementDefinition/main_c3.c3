// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Link
{
    Link* next;
    int data;
}

fn void show(Link* p)
{
    for (; p != null; p = p.next)
    {
        io::printf("%d", p.data);
        if (p.next != null)
        {
            io::print(" -> ");
        }
    }
    io::printn("");
}

fn void main()
{
    Link c = { null, 3 };
    Link b = { &c, 2 };
    Link a = { &b, 1 };
    show(&a);
    a.next.data = 20;          // the data member is mutable
    show(&a);
    a.next = a.next.next;      // so is the link: unlink the middle element
    show(&a);
}
