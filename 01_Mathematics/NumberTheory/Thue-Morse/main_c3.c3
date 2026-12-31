// Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void main()
{
    DString m;
    m.append("0");
    io::printn(m.str_view());
    for (int i = 0; i < 6; i++)
    {
        sz n = m.len();
        for (sz j = 0; j < n; j++)
        {
            m.append_char(m[j] == '0' ? '1' : '0');
        }
        io::printn(m.str_view());
    }
}
