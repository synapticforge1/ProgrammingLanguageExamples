// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int MAX_DEPTH = 256;

struct Stack
{
    int[MAX_DEPTH] data;
    int depth;
}

fn void Stack.push(&self, int x)
{
    self.data[self.depth++] = x;
}

fn int Stack.pop(&self)
{
    return self.data[--self.depth];
}

fn bool Stack.empty(&self)
{
    return self.depth == 0;
}

fn String tf(bool b)
{
    return b ? "true" : "false";
}

fn void main()
{
    Stack s;
    io::printfn("empty: %s", tf(s.empty()));
    for (int i = 1; i <= 3; i++)
    {
        s.push(i);
        io::printfn("push %d", i);
    }
    io::printfn("empty: %s", tf(s.empty()));
    while (!s.empty())
    {
        io::printfn("pop %d", s.pop());
    }
    io::printfn("empty: %s", tf(s.empty()));
}
