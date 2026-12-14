// Rosetta Code: Burrows–Wheeler transform - https://rosettacode.org/wiki/Burrows%E2%80%93Wheeler_transform
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const char STX = 2;
const char ETX = 3;
const int MAXN = 64;

struct Row
{
    char[MAXN] c;
}

// Strict byte-wise comparison of the first n bytes of two rows.
fn bool less(Row* a, Row* b, int n)
{
    for (int k = 0; k < n; k++)
    {
        if (a.c[k] != b.c[k]) return a.c[k] < b.c[k];
    }
    return false;
}

// Insertion sort; the rows are all different, so stability does not matter.
fn void sort_rows(Row[] table, int n)
{
    for (int i = 1; i < table.len; i++)
    {
        Row key = table[i];
        int j = i - 1;
        while (j >= 0 && less(&key, &table[j], n))
        {
            table[j + 1] = table[j];
            j--;
        }
        table[j + 1] = key;
    }
}

// Writes the transform into r and returns its length, or -1 if s holds STX or ETX.
fn int bwt(String s, char[] r)
{
    foreach (ch : s)
    {
        if (ch == STX || ch == ETX) return -1;
    }
    int len = (int)s.len + 2;
    char[MAXN] ss;
    ss[0] = STX;
    for (int i = 0; i < s.len; i++) ss[i + 1] = s[i];
    ss[len - 1] = ETX;
    Row[MAXN] table;
    for (int i = 0; i < len; i++)
    {
        for (int j = 0; j < len; j++) table[i].c[j] = ss[(i + j) % len];
    }
    sort_rows(table[0:len], len);
    for (int i = 0; i < len; i++) r[i] = table[i].c[len - 1];
    return len;
}

fn int ibwt(char[] r, int len, char[] s)
{
    Row[MAXN] table;
    for (int i = 0; i < len; i++)
    {
        for (int k = 0; k < MAXN; k++) table[i].c[k] = 0;
    }
    for (int i = 0; i < len; i++)
    {
        for (int j = 0; j < len; j++)
        {
            for (int k = len - 1; k > 0; k--) table[j].c[k] = table[j].c[k - 1];
            table[j].c[0] = r[j];
        }
        sort_rows(table[0:len], len);
    }
    for (int i = 0; i < len; i++)
    {
        if (table[i].c[len - 1] == ETX)
        {
            for (int k = 1; k < len - 1; k++) s[k - 1] = table[i].c[k];
            return len - 2;
        }
    }
    return 0;
}

fn void print_printable(char[] t, int n)
{
    for (int i = 0; i < n; i++)
    {
        char c = t[i];
        if (c == STX)
        {
            c = '^';
        }
        else if (c == ETX)
        {
            c = '|';
        }
        io::printf("%c", c);
    }
}

fn void main()
{
    String[6] tests = {
        "banana",
        "appellee",
        "dogwood",
        "TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
        "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
        "\x02ABC\x03",
    };
    foreach (test : tests)
    {
        print_printable((char[])test, (int)test.len);
        io::printn("");
        io::print(" --> ");
        char[MAXN] r;
        int rl = bwt(test, &r);
        if (rl < 0)
        {
            io::printn("String can't contain STX or ETX");
            continue;
        }
        print_printable(&r, rl);
        io::printn("");
        char[MAXN] s;
        int sl = ibwt(&r, rl, &s);
        io::print(" --> ");
        print_printable(&s, sl);
        io::printn("");
        io::printn("");
    }
}
