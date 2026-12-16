// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Transliterated from main_py.py (Rosetta Code has no C3 solution); the tokenizer is written by hand instead of with a regex. Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

enum Kind : int
{
    LIST,
    STR,
    NUM, // text holds the printed number
}

// A parsed value: a list (kids are indexes into the pool), a string or a number (text).
struct Node
{
    Kind kind;
    String text;
    int[16] kids;
    int nkids;
}

Node[64] pool;
int pool_used;

fn int new_node(Kind kind, String text)
{
    int id = pool_used++;
    pool[id].kind = kind;
    pool[id].text = text;
    pool[id].nkids = 0;
    return id;
}

fn void add_kid(int parent, int kid)
{
    pool[parent].kids[pool[parent].nkids++] = kid;
}

fn bool is_space(char c)
{
    return c == ' ' || (c >= 9 && c <= 13);
}

fn bool is_digit(char c)
{
    return c >= '0' && c <= '9';
}

// -?\d+(\.\d+)?
fn bool is_number(String t)
{
    int i = 0;
    int n = (int)t.len;
    if (i < n && t[i] == '-') i++;
    int d0 = i;
    while (i < n && is_digit(t[i])) i++;
    if (i == d0) return false;
    if (i == n) return true;
    if (t[i] != '.') return false;
    i++;
    int d1 = i;
    while (i < n && is_digit(t[i])) i++;
    return i > d1 && i == n;
}

fn int parse_sexp(String s)
{
    int[16] stack;
    int sp = 0;
    int cur = new_node(LIST, "");
    int i = 0;
    int n = (int)s.len;
    while (i < n)
    {
        char c = s[i];
        int close = -1;
        if (c == '"')
        {
            for (int k = i + 1; k < n; k++)
            {
                if (s[k] == '"')
                {
                    close = k;
                    break;
                }
            }
        }
        if (is_space(c))
        {
            i++;
        }
        else if (c == '(')
        {
            stack[sp++] = cur;
            cur = new_node(LIST, "");
            i++;
        }
        else if (c == ')')
        {
            assert(sp > 0, "Trouble with nesting of brackets");
            int tmpout = cur;
            cur = stack[--sp];
            add_kid(cur, tmpout);
            i++;
        }
        else if (close >= 0)
        {
            add_kid(cur, new_node(STR, s[i + 1:close - i - 1]));
            i = close + 1;
        }
        else
        {
            int j = i;
            while (j < n && !is_space(s[j]) && s[j] != '(' && s[j] != ')') j++;
            String tok = s[i:j - i];
            if (is_number(tok))
            {
                double v = tok.to_double()!!;
                if (v == (double)(long)v)
                {
                    add_kid(cur, new_node(NUM, string::format(mem, "%d", (long)v)));
                }
                else
                {
                    add_kid(cur, new_node(NUM, string::format(mem, "%g", v)));
                }
            }
            else
            {
                add_kid(cur, new_node(STR, tok));
            }
            i = j;
        }
    }
    assert(sp == 0, "Trouble with nesting of brackets");
    return pool[cur].kids[0];
}

// The parsed list as Python prints it: strings in single quotes, numbers bare.
fn void repr_sexp(DString* sb, int e)
{
    switch (pool[e].kind)
    {
        case LIST:
            sb.append('[');
            for (int k = 0; k < pool[e].nkids; k++)
            {
                if (k > 0) sb.append(", ");
                repr_sexp(sb, pool[e].kids[k]);
            }
            sb.append(']');
        case STR:
            sb.append('\'');
            sb.append(pool[e].text);
            sb.append('\'');
        case NUM:
            sb.append(pool[e].text);
    }
}

fn void print_sexp(DString* sb, int e)
{
    switch (pool[e].kind)
    {
        case LIST:
            sb.append('(');
            for (int k = 0; k < pool[e].nkids; k++)
            {
                if (k > 0) sb.append(' ');
                print_sexp(sb, pool[e].kids[k]);
            }
            sb.append(')');
        case STR:
            bool quote = false;
            foreach (ch : pool[e].text)
            {
                if (is_space(ch) || ch == '(' || ch == ')') quote = true;
            }
            if (quote) sb.append('"');
            sb.append(pool[e].text);
            if (quote) sb.append('"');
        case NUM:
            sb.append(pool[e].text);
    }
}

fn void main()
{
    String sexp = " ( ( data \"quoted data\" 123 4.5)\n         (data (123 (4.5) \"(more\" \"data)\")))";

    DString shown;
    foreach (ch : sexp)
    {
        if (ch == '\n')
        {
            shown.append("\\n");
        }
        else
        {
            shown.append(ch);
        }
    }
    io::printfn("Input S-expression: '%s'", shown.str_view());
    int parsed = parse_sexp(sexp);

    DString b1;
    repr_sexp(&b1, parsed);
    io::printfn("\nParsed to Python: %s", b1.str_view());

    DString b2;
    print_sexp(&b2, parsed);
    io::printfn("\nThen back to: '%s'", b2.str_view());
}
