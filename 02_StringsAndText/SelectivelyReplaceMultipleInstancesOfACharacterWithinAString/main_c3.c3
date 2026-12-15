// Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Rule
{
    char ch;
    int n;
    char rep;
}

// replacement for the nth occurrence (1-based) of a character
const Rule[6] RULES = {
    { 'a', 1, 'A' },
    { 'a', 2, 'B' },
    { 'a', 4, 'C' },
    { 'a', 5, 'D' },
    { 'b', 1, 'E' },
    { 'r', 2, 'F' },
};

fn void tr_string(String old, char[] out)
{
    int[256] seen;
    foreach (k, c : old)
    {
        seen[c]++;
        int i = seen[c];
        out[k] = c;
        foreach (r : RULES)
        {
            if (r.ch == c && r.n == i)
            {
                out[k] = r.rep;
            }
        }
    }
}

fn void main()
{
    String old = "abracadabra";
    char[11] out;
    tr_string(old, &out);
    io::printfn("%s -> %s", old, (String)out[0..10]);
}
