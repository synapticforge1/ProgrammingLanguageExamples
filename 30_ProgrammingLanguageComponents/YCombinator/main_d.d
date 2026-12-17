// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
import std.stdio, std.traits, std.algorithm, std.range, std.conv;

auto Y(S, T...)(S delegate(T) delegate(S delegate(T)) f) {
    static struct F {
        S delegate(T) delegate(F) f;
        alias f this;
    }
    return (x => x(x))(F(x => f((T v) => x(x)(v))));
}

void main() { // Demo code:
    auto factorial = Y((int delegate(int) self) =>
        (int n) => n <= 1 ? 1 : n * self(n - 1)
    );

    auto fibonacci = Y((int delegate(int) self) =>
        (int n) => n <= 2 ? 1 : self(n - 1) + self(n - 2)
    );

    writeln("Factorial(1..10)   : ", iota(1, 11).map!factorial.map!(to!string).joiner("  "));
    writeln("Fibonacci(1..10)   : ", iota(1, 11).map!fibonacci.map!(to!string).joiner("  "));
}
