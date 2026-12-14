// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Link
{
    Link* next;
    String data;
}

fn void main()
{
    Link nymph = { null, "nymph" };
    Link waltz = { &nymph, "waltz" };
    Link quick = { &waltz, "quick" };
    Link vex = { &quick, "vex" };
    Link fjords = { &vex, "fjords" };
    Link big = { &fjords, "big" };
    for (Link* iter = &big; iter != null; iter = iter.next)
    {
        io::print(iter.data);
        if (iter.next != null)
        {
            io::print(" -> ");
        }
    }
    io::printn("");
}
