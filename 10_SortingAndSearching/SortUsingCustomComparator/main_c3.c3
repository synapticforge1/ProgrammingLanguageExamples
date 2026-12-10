// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn char lower(char c) => (c >= 'A' && c <= 'Z') ? c + 32 : c;

// descending length, then ascending case-insensitive order
fn bool less(String l, String r)
{
    if (l.len != r.len) return l.len > r.len;
    foreach (i, c : l)
    {
        char a = lower(c);
        char b = lower(r[i]);
        if (a != b) return a < b;
    }
    return false;
}

fn void main()
{
    String[8] strings = { "Here", "are", "some", "sample", "strings", "to", "be", "sorted" };
    // insertion sort
    for (usz i = 1; i < strings.len; i++)
    {
        String key = strings[i];
        int j = (int)i - 1;
        while (j >= 0 && less(key, strings[j]))
        {
            strings[j + 1] = strings[j];
            j--;
        }
        strings[j + 1] = key;
    }
    foreach (i, s : strings)
    {
        if (i > 0) io::print(" ");
        io::print(s);
    }
    io::printn("");
}
