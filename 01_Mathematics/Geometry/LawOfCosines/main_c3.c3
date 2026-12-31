// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

struct Triple
{
    int a;
    int b;
    int c;
}

fn int isqrt(int n)
{
    int r = (int)math::sqrt((double)n);
    while (r * r > n) r--;
    while ((r + 1) * (r + 1) <= n) r++;
    return r;
}

fn bool before(Triple x, Triple y)
{
    if (x.a != y.a) return x.a < y.a;
    if (x.b != y.b) return x.b < y.b;
    return x.c < y.c;
}

// Fills out with the sorted triples (a <= b <= c) of sides 1..n with a*a + b*b + coeff*a*b == c*c, lowest first.
fn int triples(int n, int coeff, Triple[] out)
{
    int count = 0;
    for (int a = 1; a <= n; a++)
    {
        for (int b = 1; b <= a; b++)
        {
            int c2 = a * a + b * b + coeff * a * b;
            int c = isqrt(c2);
            if (c <= n && c * c == c2)
            {
                int[3] t = { a, b, c };
                for (int i = 0; i < 3; i++)
                {
                    for (int j = i + 1; j < 3; j++)
                    {
                        if (t[j] < t[i])
                        {
                            int s = t[i];
                            t[i] = t[j];
                            t[j] = s;
                        }
                    }
                }
                out[count] = { t[0], t[1], t[2] };
                count++;
            }
        }
    }
    for (int i = 1; i < count; i++)
    {
        Triple key = out[i];
        int j = i - 1;
        while (j >= 0 && before(key, out[j]))
        {
            out[j + 1] = out[j];
            j--;
        }
        out[j + 1] = key;
    }
    return count;
}

// The 60 degree triples for sides 1..n whose sides are not all equal, counted without keeping them.
fn int count_not_all_equal(int n)
{
    int count = 0;
    for (int a = 1; a <= n; a++)
    {
        for (int b = 1; b <= a; b++)
        {
            int c2 = a * a + b * b - a * b;
            int c = isqrt(c2);
            if (c <= n && c * c == c2 && !(a == b && b == c)) count++;
        }
    }
    return count;
}

fn void main()
{
    io::printn("Integer triangular triples for sides 1..13:");
    int[3] angles = { 90, 60, 120 };
    int[3] coeffs = { 0, -1, 1 };
    Triple[64] found;
    for (int k = 0; k < 3; k++)
    {
        int count = triples(13, coeffs[k], &found);
        io::printf("  %3d degrees has %d solutions:\n    [", angles[k], count);
        for (int i = 0; i < count; i++)
        {
            if (i > 0) io::print(", ");
            io::printf("(%d, %d, %d)", found[i].a, found[i].b, found[i].c);
        }
        io::printn("]");
    }
    io::printfn("Extra credit: %d", count_not_all_equal(10000));
}
