// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int get_code(char c)
{
    switch (c)
    {
        case 'B': case 'F': case 'P': case 'V': return 1;
        case 'C': case 'G': case 'J': case 'K': case 'Q': case 'S': case 'X': case 'Z': return 2;
        case 'D': case 'T': return 3;
        case 'L': return 4;
        case 'M': case 'N': return 5;
        case 'R': return 6;
        case 'H': case 'W': return -1;
        default: return 0;
    }
}

fn char upper(char c)
{
    if (c >= 'a' && c <= 'z') return c - 32;
    return c;
}

fn void soundex(String s, char[4]* out)
{
    *out = { '0', '0', '0', '0' };
    (*out)[0] = upper(s[0]);
    int prev = get_code(upper(s[0]));
    int count = 1;
    for (usz i = 1; i < s.len; i++)
    {
        if (count == 4) break;
        int curr = get_code(upper(s[i]));
        if (curr > 0 && curr != prev)
        {
            (*out)[count] = (char)('0' + curr);
            count++;
        }
        if (curr != -1) prev = curr;
    }
}

fn void main()
{
    String[16] names = { "Ashcraft", "Ashcroft", "Gauss", "Ghosh", "Hilbert", "Heilbronn", "Lee", "Lloyd",
                         "Moses", "Pfister", "Robert", "Rupert", "Rubin", "Tymczak", "Soundex", "Example" };
    String[16] codes = { "A261", "A261", "G200", "G200", "H416", "H416", "L000", "L300",
                         "M220", "P236", "R163", "R163", "R150", "T522", "S532", "E251" };
    foreach (i, name : names)
    {
        char[4] got;
        soundex(name, &got);
        io::printf("%s", name);
        for (usz k = name.len; k < 9; k++) io::print(" ");
        String g = (String)got[..];
        io::printfn(" -> %s -> %s", codes[i], g == codes[i]);
    }
}
