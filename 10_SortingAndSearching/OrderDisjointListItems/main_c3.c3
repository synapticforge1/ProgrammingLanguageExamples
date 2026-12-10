// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int MAXT = 16;

struct List
{
    String[MAXT] t;
    int n;
}

// tokens: whitespace-separated words if the text has a space, else single characters
fn void toks(String s, List* l)
{
    l.n = 0;
    bool has_space = false;
    foreach (c : s) if (c == ' ') has_space = true;
    if (has_space)
    {
        usz p = 0;
        while (p < s.len)
        {
            usz k = 0;
            while (p + k < s.len && s[p + k] != ' ') k++;
            l.t[l.n] = s[p:k];
            l.n++;
            p += k;
            while (p < s.len && s[p] == ' ') p++;
        }
    }
    else
    {
        for (usz i = 0; i < s.len; i++)
        {
            l.t[l.n] = s[i:1];
            l.n++;
        }
    }
}

fn void join(List* l, char[] out, usz* len)
{
    usz n = 0;
    for (int i = 0; i < l.n; i++)
    {
        if (i > 0) { out[n] = ' '; n++; }
        foreach (c : l.t[i]) { out[n] = c; n++; }
    }
    *len = n;
}

fn void order_disjoint(List* data, List* items)
{
    int[MAXT] idx;
    bool[MAXT] used;
    int k = 0;
    for (int i = 0; i < items.n; i++)
    {
        for (int j = 0; j < data.n; j++)
        {
            if (!used[j] && data.t[j] == items.t[i]) { used[j] = true; idx[k] = j; k++; break; }
        }
    }
    for (int a = 1; a < k; a++)
    {
        int v = idx[a];
        int b = a - 1;
        while (b >= 0 && idx[b] > v) { idx[b + 1] = idx[b]; b--; }
        idx[b + 1] = v;
    }
    for (int i = 0; i < k; i++) data.t[idx[i]] = items.t[i];
}

fn void main()
{
    String[2][15] cases = {
        {"the cat sat on the mat", "mat cat"}, {"the cat sat on the mat", "cat mat"},
        {"ABCABCABC", "CACA"}, {"ABCABDABE", "EADA"}, {"AB", "B"}, {"AB", "BA"}, {"ABBA", "BA"},
        {"", ""}, {"A", "A"}, {"AB", ""}, {"ABBA", "AB"}, {"ABAB", "AB"}, {"ABAB", "BABA"},
        {"ABCCBA", "ACAC"}, {"ABCCBA", "CACA"}};
    for (int c = 0; c < 15; c++)
    {
        List d;
        List it;
        char[128] a;
        char[128] b;
        char[128] r;
        usz al;
        usz bl;
        usz rl;
        toks(cases[c][0], &d);
        toks(cases[c][1], &it);
        join(&d, &a, &al);
        join(&it, &b, &bl);
        order_disjoint(&d, &it);
        join(&d, &r, &rl);
        io::printfn("Data M: %-24s Order N: %-9s -> M' '%s'",
            string::tformat("'%s'", (String)a[:al]), string::tformat("'%s'", (String)b[:bl]), (String)r[:rl]);
    }
}
