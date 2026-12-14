// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// An element is either an integer or a string (the shared data mixes both).
struct Item
{
    bool is_str;
    int n;
    String s;
}

fn Item num(int n) => { false, n, "" };
fn Item str(String s) => { true, 0, s };

fn bool same(Item a, Item b)
{
    if (a.is_str != b.is_str)
    {
        return false;
    }
    return a.is_str ? a.s == b.s : a.n == b.n;
}

fn bool elem(Item[] a, usz n, Item e)
{
    for (usz i = 0; i < n; i++)
    {
        if (same(a[i], e))
        {
            return true;
        }
    }
    return false;
}

// Removes the duplicates in place, keeping the first occurrences; returns how many remain. O(n ^ 2).
fn usz nub(Item[] a)
{
    usz m = 0;
    for (usz i = 0; i < a.len; i++)
    {
        if (!elem(a, m, a[i]))
        {
            a[m++] = a[i];
        }
    }
    return m;
}

fn void main()
{
    Item[12] a = { num(1), num(2), num(3), str("a"), str("b"), str("c"),
                   num(2), num(3), num(4), str("b"), str("c"), str("d") };
    usz n = nub(&a);

    io::print("[");
    for (usz i = 0; i < n; i++)
    {
        if (i > 0)
        {
            io::print(", ");
        }
        if (a[i].is_str)
        {
            io::printf("'%s'", a[i].s);
        }
        else
        {
            io::printf("%d", a[i].n);
        }
    }
    io::printn("]");
}
