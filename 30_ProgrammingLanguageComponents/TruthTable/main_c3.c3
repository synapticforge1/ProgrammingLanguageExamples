// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no eval, so a small recursive-descent evaluator reads the infix text (single-letter variables; & binds tighter than ^, ^ tighter than |; parentheses).
import std::io;

struct Evaluator
{
    String text;
    int[256] env;
    int pos;
}

fn char Evaluator.peek(&self)
{
    while (self.pos < self.text.len && self.text[self.pos] == ' ') self.pos++;
    return self.pos < self.text.len ? self.text[self.pos] : 0;
}

fn int Evaluator.parse_or(&self)
{
    int v = self.parse_xor();
    while (self.peek() == '|') { self.pos++; v |= self.parse_xor(); }
    return v;
}

fn int Evaluator.parse_xor(&self)
{
    int v = self.parse_and();
    while (self.peek() == '^') { self.pos++; v ^= self.parse_and(); }
    return v;
}

fn int Evaluator.parse_and(&self)
{
    int v = self.parse_atom();
    while (self.peek() == '&') { self.pos++; v &= self.parse_atom(); }
    return v;
}

fn int Evaluator.parse_atom(&self)
{
    char c = self.peek();
    self.pos++;
    if (c == '(')
    {
        int v = self.parse_or();
        self.peek();
        self.pos++; // the closing parenthesis
        return v;
    }
    return self.env[c];
}

fn void main()
{
    while (true)
    {
        io::print("\nBoolean expression: ");
        io::stdout().flush()!!;
        String? line = io::treadline();
        if (catch line) break;
        String bexp = line.trim();
        if (bexp.len == 0) break;
        char[26] names;
        int n = 0;
        foreach (c : bexp)
        {
            if (c < 'A' || c > 'Z') continue;
            bool seen = false;
            for (int i = 0; i < n; i++) if (names[i] == c) seen = true;
            if (!seen) names[n++] = c;
        }
        io::print("\n");
        for (int i = 0; i < n; i++)
        {
            if (i > 0) io::print(" ");
            io::printf("%c", names[i]);
        }
        io::printfn(" : %s", bexp);
        for (int mask = 0; mask < (1 << n); mask++)
        {
            Evaluator ev = { .text = bexp };
            for (int i = 0; i < n; i++)
            {
                int v = (mask >> (n - 1 - i)) & 1;
                ev.env[names[i]] = v;
                if (i > 0) io::print(" ");
                io::printf("%d", v);
            }
            io::printfn(" : %d", ev.parse_or());
        }
    }
    io::printn("\nThank you");
}
