// Rosetta Code: String concatenation - https://rosettacode.org/wiki/String_concatenation
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int main()
{
    String s = "hello";
    io::printn(s.tconcat(" world"));

    String s2 = s.tconcat(" world");
    io::printn(s2);
    return 0;
}
