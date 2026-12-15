// Rosetta Code: String append - https://rosettacode.org/wiki/String_append
// Transliterated from main_rs.rs (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void main()
{
    DString s;
    s.append("12345678");
    s.append("9!");
    io::printn(s.str_view());
}
