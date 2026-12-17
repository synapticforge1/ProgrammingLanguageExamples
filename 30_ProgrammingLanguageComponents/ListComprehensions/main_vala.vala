// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala has no list comprehensions: Triples1 is nested loops appending to an array list, Triples2 calls a delegate
// (a bind), and Triples3 builds every ordered candidate and then filters.
struct Triple {
    public int x;
    public int y;
    public int z;
}

delegate void Emit (int x, int y, int z);

void show (string label, Triple[] ts) {
    var sb = new StringBuilder ();
    for (int i = 0; i < ts.length; i++) {
        if (i > 0) sb.append (", ");
        sb.append ("(%d, %d, %d)".printf (ts[i].x, ts[i].y, ts[i].z));
    }
    print ("%s: [%s]\n", label, sb.str);
}

void bind_triples (int n, Emit emit) {
    for (int x = 1; x <= n; x++)
        for (int y = x; y <= n; y++)
            for (int z = y; z <= n; z++)
                if (x * x + y * y == z * z) emit (x, y, z);
}

void main () {
    int n = 20;

    Triple[] t1 = {};
    for (int x = 1; x <= n; x++)
        for (int y = x; y <= n; y++)
            for (int z = y; z <= n; z++)
                if (x * x + y * y == z * z) t1 += Triple () { x = x, y = y, z = z };
    show ("Triples1", t1);

    Triple[] t2 = {};
    bind_triples (n, (x, y, z) => { t2 += Triple () { x = x, y = y, z = z }; });
    show ("Triples2", t2);

    Triple[] t3 = {};
    for (int a = 1; a <= n; a++)
        for (int b = 1; b <= n; b++)
            for (int c = 1; c <= n; c++)
                if (a * a + b * b == c * c && a <= b && b <= c) t3 += Triple () { x = a, y = b, z = c };
    show ("Triples3", t3);
}
