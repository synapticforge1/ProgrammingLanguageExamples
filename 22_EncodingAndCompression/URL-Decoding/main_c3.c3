// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

fn int hexval(char c)
{
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

// Returns "" on a malformed escape.
fn String decode(String s)
{
    DString out;
    out.tinit();
    for (usz i = 0; i < s.len; i++)
    {
        char c = s[i];
        if (c == '+')
        {
            c = ' ';
        }
        else if (c == '%')
        {
            if (i + 2 >= s.len) return "";
            int h = hexval(s[i + 1]);
            int l = hexval(s[i + 2]);
            if (h < 0 || l < 0) return "";
            c = (char)(h * 16 + l);
            i += 2;
        }
        out.append_char(c);
    }
    return out.str_view();
}

fn void main()
{
    String[3] urls = { "http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35" };
    foreach (url : urls)
    {
        String decoded = decode(url);
        io::printn(decoded.len == 0 ? "bad string" : decoded);
    }
}
