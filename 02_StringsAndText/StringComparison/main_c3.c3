// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void report(String a, String b, int ord)
{
    io::printn();
    if (ord < 0) io::printfn("%s is strictly less than %s", a, b);
    if (ord <= 0) io::printfn("%s is less than or equal to %s", a, b);
    if (ord > 0) io::printfn("%s is strictly greater than %s", a, b);
    if (ord >= 0) io::printfn("%s is greater than or equal to %s", a, b);
    if (ord == 0) io::printfn("%s is equal to %s", a, b);
    if (ord != 0) io::printfn("%s is not equal to %s", a, b);
}

// Bytewise lexical order: -1, 0 or 1.
fn int cmp_str(String a, String b)
{
    usz n = a.len < b.len ? a.len : b.len;
    for (usz i = 0; i < n; i++)
    {
        if (a[i] < b[i]) return -1;
        if (a[i] > b[i]) return 1;
    }
    if (a.len < b.len) return -1;
    if (a.len > b.len) return 1;
    return 0;
}

fn void compare_str(String a, String b)
{
    report(string::tformat("'%s'", a), string::tformat("'%s'", b), cmp_str(a, b));
}

fn void compare_int(int a, int b)
{
    report(string::tformat("%d", a), string::tformat("%d", b), a < b ? -1 : (a > b ? 1 : 0));
}

fn void main()
{
    compare_str("YUP", "YUP");
    compare_str("BALL", "BELL");
    compare_str("24", "123");
    compare_int(24, 123);
    compare_int(5, 5);
}
