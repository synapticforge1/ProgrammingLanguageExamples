// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn bool str_less(String a, String b)
{
    usz n = a.len < b.len ? a.len : b.len;
    for (usz i = 0; i < n; i++)
    {
        if (a[i] != b[i]) return a[i] < b[i];
    }
    return a.len < b.len;
}

fn void main()
{
    String x = "lions, tigers, and";
    String y = "bears, oh my!";
    String z = "(from the \"Wizard of OZ\")";
    io::printfn("Before: x = %s; y = %s; z = %s", x, y, z);
    if (str_less(y, x)) { String t = x; x = y; y = t; }
    if (str_less(z, y)) { String t = y; y = z; z = t; }
    if (str_less(y, x)) { String t = x; x = y; y = t; }
    io::printfn("After:  x = %s; y = %s; z = %s", x, y, z);

    int a = 77444;
    int b = -12;
    int c = 0;
    io::printfn("Before: x = %d; y = %d; z = %d", a, b, c);
    if (a > b) { int t = a; a = b; b = t; }
    if (b > c) { int t = b; b = c; c = t; }
    if (a > b) { int t = a; a = b; b = t; }
    io::printfn("After:  x = %d; y = %d; z = %d", a, b, c);
}
