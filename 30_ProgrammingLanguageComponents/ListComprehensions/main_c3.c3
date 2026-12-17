// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no list comprehensions: Triples1 is nested loops appending to a List, Triples2 calls a callback (a bind),
// and Triples3 builds every ordered candidate and then filters.
import std::io, std::collections::list;

struct Triple
{
    int x, y, z;
}

alias TripleList = List{Triple};
alias Emit = fn void(TripleList*, int, int, int);

fn void emit(TripleList* l, int x, int y, int z)
{
    l.push({ x, y, z });
}

fn void bind_triples(int n, TripleList* l, Emit f)
{
    for (int x = 1; x <= n; x++)
    {
        for (int y = x; y <= n; y++)
        {
            for (int z = y; z <= n; z++)
            {
                if (x * x + y * y == z * z) f(l, x, y, z);
            }
        }
    }
}

fn void show(String label, TripleList* l)
{
    io::printf("%s: [", label);
    foreach (i, t : *l)
    {
        if (i > 0) io::print(", ");
        io::printf("(%d, %d, %d)", t.x, t.y, t.z);
    }
    io::printn("]");
}

fn void main()
{
    int n = 20;

    TripleList t1;
    t1.tinit();
    for (int x = 1; x <= n; x++)
    {
        for (int y = x; y <= n; y++)
        {
            for (int z = y; z <= n; z++)
            {
                if (x * x + y * y == z * z) t1.push({ x, y, z });
            }
        }
    }
    show("Triples1", &t1);

    TripleList t2;
    t2.tinit();
    bind_triples(n, &t2, &emit);
    show("Triples2", &t2);

    TripleList all;
    all.tinit();
    for (int a = 1; a <= n; a++)
    {
        for (int b = 1; b <= n; b++)
        {
            for (int c = 1; c <= n; c++) all.push({ a, b, c });
        }
    }
    TripleList t3;
    t3.tinit();
    foreach (t : all)
    {
        if (t.x * t.x + t.y * t.y == t.z * t.z && t.x <= t.y && t.y <= t.z) t3.push(t);
    }
    show("Triples3", &t3);
}
