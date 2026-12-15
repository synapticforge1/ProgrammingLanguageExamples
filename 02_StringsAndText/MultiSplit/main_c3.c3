// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void multisplit(String text, String[] sep)
{
    usz lastmatch = 0;
    usz i = 0;
    bool first = true;
    io::print("[");
    while (i < text.len)
    {
        bool matched = false;
        foreach (j, s : sep)
        {
            if (i + s.len <= text.len && text[i:s.len] == s)
            {
                if (i > lastmatch)
                {
                    if (!first) io::print(", ");
                    first = false;
                    io::printf("'%s'", text[lastmatch..i - 1]);
                }
                if (!first) io::print(", ");
                first = false;
                io::printf("(%d, %d)", (int)j, (int)i);
                i += s.len;
                lastmatch = i;
                matched = true;
                break;
            }
        }
        if (!matched) i++;
    }
    if (i > lastmatch)
    {
        if (!first) io::print(", ");
        io::printf("'%s'", text[lastmatch..i - 1]);
    }
    io::printn("]");
}

fn void main()
{
    multisplit("a!===b=!=c", { "==", "!=", "=" });
    multisplit("a!===b=!=c", { "!=", "==", "=" });
}
