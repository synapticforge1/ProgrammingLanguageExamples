// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::collections::list;

struct Entry
{
    int prec;
    String expr;
    String rep;
}

fn String parse_rpn(String e)
{
    List{Entry} stack;
    stack.tinit();
    io::printn("TOKEN  STACK");
    foreach (tok : e.tsplit(" "))
    {
        int p = 0;
        if (tok.len == 1)
        {
            switch (tok[0])
            {
                case '^': p = 4;
                case '*':
                case '/': p = 3;
                case '+':
                case '-': p = 2;
            }
        }
        if (p != 0)
        {
            bool r_assoc = tok[0] == '^';
            Entry rhs = stack.pop()!!;
            Entry* lhs = &stack[stack.len() - 1];
            String l = lhs.expr;
            if (lhs.prec < p || (lhs.prec == p && r_assoc))
            {
                l = "(".tconcat(l).tconcat(")");
            }
            String r = rhs.expr;
            if (rhs.prec < p || (rhs.prec == p && !r_assoc))
            {
                r = "(".tconcat(r).tconcat(")");
            }
            lhs.rep = "Node(".tconcat(rhs.rep).tconcat(",'").tconcat(tok).tconcat("',").tconcat(lhs.rep).tconcat(")");
            lhs.expr = l.tconcat(" ").tconcat(tok).tconcat(" ").tconcat(r);
            lhs.prec = p;
        }
        else
        {
            stack.push({ 9, tok, "'".tconcat(tok).tconcat("'") });
        }
        io::printf("%s", tok);
        for (usz k = tok.len; k < 7; k++) io::printf(" ");
        io::printf("[");
        foreach (k, s : stack)
        {
            if (k > 0) io::printf(", ");
            io::printf("%s", s.rep);
        }
        io::printn("]");
    }
    return stack[0].expr;
}

fn void main()
{
    String[2] tests = { "3 4 2 * 1 5 - 2 3 ^ ^ / +", "1 2 + 3 4 + ^ 5 6 + ^" };
    foreach (i, t : tests)
    {
        if (i > 0) io::printn();
        String result = parse_rpn(t);
        io::printfn("Input:  %s", t);
        io::printfn("Output: %s", result);
    }
}
