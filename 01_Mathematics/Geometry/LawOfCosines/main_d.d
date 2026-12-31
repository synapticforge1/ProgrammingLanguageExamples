// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.algorithm : filter, map, sort;
import std.array : array;
import std.format : format;
import std.math : sqrt;
import std.range : walkLength;
import std.stdio : writefln, writeln;
import std.string : join;

int isqrt(int n)
{
    int r = cast(int) sqrt(cast(double) n);
    while (r * r > n) r--;
    while ((r + 1) * (r + 1) <= n) r++;
    return r;
}

// The sorted triples (a <= b <= c) of sides 1..n with a*a + b*b + coeff*a*b == c*c, lowest first.
int[3][] triples(int n, int coeff)
{
    int[3][] found;
    foreach (a; 1 .. n + 1)
    {
        foreach (b; 1 .. a + 1)
        {
            int c2 = a * a + b * b + coeff * a * b;
            int c = isqrt(c2);
            if (c <= n && c * c == c2)
            {
                int[3] t = [a, b, c];
                t[].sort();
                found ~= t;
            }
        }
    }
    found.sort!((x, y) => x[] < y[]);
    return found;
}

void main()
{
    writeln("Integer triangular triples for sides 1..13:");
    immutable angles = [90, 60, 120];
    immutable coeffs = [0, -1, 1];
    foreach (k; 0 .. 3)
    {
        auto t = triples(13, coeffs[k]);
        writefln("  %3d degrees has %d solutions:\n    [%s]", angles[k], t.length,
                 t.map!(x => format("(%d, %d, %d)", x[0], x[1], x[2])).join(", "));
    }
    auto t60 = triples(10000, -1);
    writeln("Extra credit: ", t60.filter!(x => x[0] != x[1] || x[1] != x[2]).walkLength);
}
