// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

ulong ackermann(in ulong m, in ulong n) pure nothrow @nogc {
    if (m == 0)
        return n + 1;
    if (n == 0)
        return ackermann(m - 1, 1);
    return ackermann(m - 1, ackermann(m, n - 1));
}

void main() {
    foreach (m; 0 .. 5)
        foreach (n; 0 .. 5 - m)
            writefln("A(%d, %d) = %d", m, n, ackermann(m, n));
}
