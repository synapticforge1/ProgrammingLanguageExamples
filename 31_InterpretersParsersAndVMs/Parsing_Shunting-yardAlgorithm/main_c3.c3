// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const usz MAX = 32;
const usz MAX_ROWS = 64;

// the steps, five cells per row: token, action, RPN output, operator stack, notes
String[MAX_ROWS * 5] cells;
usz n_rows;

String[MAX] outq;
usz n_out;
String[MAX] stack;
usz n_stack;

fn bool is_op(String t)
{
    return t == "^" || t == "*" || t == "/" || t == "+" || t == "-" || t == "(" || t == ")";
}

fn int prec(String t)
{
    if (t == "^") return 4;
    if (t == "*" || t == "/") return 3;
    if (t == "+" || t == "-") return 2;
    if (t == "(") return 9;
    return 0;
}

fn String join(String[] items, usz n)
{
    DString d;
    d.tinit();
    for (usz i = 0; i < n; i++)
    {
        if (i > 0) d.append_char(' ');
        d.append(items[i]);
    }
    return d.copy_str(mem);
}

fn void row(String v, String action, String note)
{
    cells[n_rows * 5 + 0] = v;
    cells[n_rows * 5 + 1] = action;
    cells[n_rows * 5 + 2] = join(&outq, n_out);
    cells[n_rows * 5 + 3] = join(&stack, n_stack);
    cells[n_rows * 5 + 4] = note;
    n_rows++;
}

fn void shunting(String[] tokens)
{
    foreach (token : tokens)
    {
        if (!is_op(token))
        {
            outq[n_out++] = token;
            row(token, "Add number to output", "");
            continue;
        }
        int p1 = prec(token);
        bool right = token == "^";
        String v = token;
        String note = "Pop ops from stack to output";
        while (n_stack > 0)
        {
            String t2 = stack[n_stack - 1];
            int p2 = prec(t2);
            if (!((!right && p1 <= p2) || (right && p1 < p2))) break;
            if (token != ")" && t2 == "(") break;
            n_stack--;
            if (t2 != "(")
            {
                outq[n_out++] = t2;
                row(v, "(Pop op)", note);
                v = "";
                note = "";
            }
            else
            {
                row(v, "(Pop & discard \"(\")", note);
                break;
            }
        }
        if (token != ")")
        {
            stack[n_stack++] = token;
            row(v, "Push op token to stack", "");
        }
        else
        {
            row(v, "Discard \")\"", "");
        }
    }
    String note = "Drain stack to output";
    while (n_stack > 0)
    {
        n_stack--;
        outq[n_out++] = stack[n_stack];
        row("", "(Pop op)", note);
        note = "";
    }
}

fn void spaces(usz n)
{
    for (usz i = 0; i < n; i++) io::print(" ");
}

fn void main()
{
    String infix = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3";
    io::printfn("For infix expression: '%s'\n", infix);
    String[] head = { "TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES" };
    shunting(infix.tsplit(" "));

    usz[5] widths;
    for (usz i = 0; i < 5; i++) widths[i] = head[i].len;
    for (usz r = 0; r < n_rows; r++)
    {
        for (usz i = 0; i < 5; i++)
        {
            if (cells[r * 5 + i].len > widths[i]) widths[i] = cells[r * 5 + i].len;
        }
    }
    for (usz i = 0; i < 5; i++)
    {
        usz pad = widths[i] - head[i].len;
        if (i > 0) io::print(" ");
        spaces(pad / 2);
        io::print(head[i]);
        spaces(pad - pad / 2);
    }
    io::printn("");
    for (usz r = 0; r < n_rows; r++)
    {
        for (usz i = 0; i < 5; i++)
        {
            String c = cells[r * 5 + i];
            if (i > 0) io::print(" ");
            io::print(c);
            spaces(widths[i] - c.len);
        }
        io::printn("");
    }
    io::printfn("\n The final output RPN is: '%s'", cells[(n_rows - 1) * 5 + 2]);
}
