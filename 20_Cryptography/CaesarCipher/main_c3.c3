// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void rot(int c, char[] str)
{
    foreach (i, ch : str)
    {
        if (ch >= 'a' && ch <= 'z')
        {
            str[i] = (char)((ch - 'a' + c) % 26 + 'a');
        }
        else if (ch >= 'A' && ch <= 'Z')
        {
            str[i] = (char)((ch - 'A' + c) % 26 + 'A');
        }
    }
}

fn void main()
{
    char[2] hi = { 'H', 'I' };
    rot(2, &hi);
    io::printfn("%s", (String)hi[:2]);
    hi = { 'H', 'I' };
    rot(20, &hi);
    io::printfn("%s", (String)hi[:2]);

    char[45] str = "The quick brown fox jumped over the lazy dogs";
    io::printfn("%s", (String)str[:45]);
    rot(11, &str);
    io::printfn("%s", (String)str[:45]);
    rot(26 - 11, &str);
    io::printfn("%s", (String)str[:45]);
}
