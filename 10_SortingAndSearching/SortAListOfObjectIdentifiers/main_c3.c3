// Rosetta Code: Sort a list of object identifiers - https://rosettacode.org/wiki/Sort_a_list_of_object_identifiers
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

const int COUNT = 6;
const String[COUNT] TEST_CASES = {
    "1.3.6.1.4.1.11.2.17.19.3.4.0.10",
    "1.3.6.1.4.1.11.2.17.5.2.0.79",
    "1.3.6.1.4.1.11.2.17.19.3.4.0.4",
    "1.3.6.1.4.1.11150.3.4.0.1",
    "1.3.6.1.4.1.11.2.17.19.3.4.0.1",
    "1.3.6.1.4.1.11150.3.4.0",
};

// a parsed representation
struct Oid
{
    String text;
    ulong[32] parts;
    int len;
}

// parse "1.3.6" into numbers
fn Oid parse_oid(String s)
{
    Oid o;
    o.text = s;
    ulong cur = 0;
    foreach (c : s)
    {
        if (c == '.')
        {
            o.parts[o.len++] = cur;
            cur = 0;
        }
        else
        {
            cur = cur * 10 + (ulong)(c - (char)48);
        }
    }
    o.parts[o.len++] = cur;
    return o;
}

// lexicographic definition: less if prefix or if element is <
fn bool less(Oid a, Oid b)
{
    for (int x = 0; x < b.len; x++)
    {
        if (x == a.len || a.parts[x] < b.parts[x]) return true;
        if (a.parts[x] > b.parts[x]) break;
    }
    return false;
}

fn void main()
{
    Oid[COUNT] oids;
    foreach (i, s : TEST_CASES) oids[i] = parse_oid(s);
    // insertion sort
    for (int i = 1; i < COUNT; i++)
    {
        Oid key = oids[i];
        int j = i - 1;
        while (j >= 0 && less(key, oids[j]))
        {
            oids[j + 1] = oids[j];
            j--;
        }
        oids[j + 1] = key;
    }
    foreach (o : oids) io::printn(o.text);
}
