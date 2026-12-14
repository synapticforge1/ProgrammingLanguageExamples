// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.array;
import std.stdio;

class Stack(T) {
    private T[] items;

    @property bool empty() { return items.empty(); }

    void push(T top) { items ~= top; }

    T pop() {
        if (this.empty)
            throw new Exception("Empty Stack.");
        auto top = items.back;
        items.popBack();
        return top;
    }
}

void main() {
    auto s = new Stack!int();
    writeln("empty: ", s.empty);
    foreach (i; 1 .. 4) {
        s.push(i);
        writeln("push ", i);
    }
    writeln("empty: ", s.empty);
    while (!s.empty)
        writeln("pop ", s.pop());
    writeln("empty: ", s.empty);
}
