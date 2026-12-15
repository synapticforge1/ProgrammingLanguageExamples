// Rosetta Code: String prepend - https://rosettacode.org/wiki/String_prepend
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

fn void main()
{
    String s = "12345678";
    s = string::tformat("0%s", s);
    io::printn(s);
}
