// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3's standard library has no regex: this is a small hand-written matcher for exactly the two patterns used,
// "string$" (literal suffix) and " a " (literal text), not a regular expression engine.
import std::io;

fn bool match_suffix(String s, String lit)
{
    if (s.len < lit.len) return false;
    return s[s.len - lit.len..] == lit;
}

// index of the first match of the literal pattern lit, or -1
fn int search_literal(String s, String lit)
{
    if (s.len < lit.len) return -1;
    for (usz i = 0; i + lit.len <= s.len; i++)
    {
        if (s[i:lit.len] == lit) return (int)i;
    }
    return -1;
}

fn void main()
{
    String t1 = "This is a string";
    String ss = " another ";

    if (match_suffix(t1, "string"))
    {
        io::printn("Ends with string.");
    }

    int so = search_literal(t1, " a ");
    if (so >= 0)
    {
        usz eo = (usz)so + 3;
        io::printfn("%s%s%s", t1[:so], ss, t1[eo..]);
    }
    else
    {
        io::printn(t1);
    }
}
