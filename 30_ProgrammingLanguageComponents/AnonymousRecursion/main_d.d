// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. The RC code asserts n >= 0; this one returns a flag for a negative n.
import std.stdio;

bool fib(in int n, out int result) pure nothrow {
    if (n < 0) return false;

    result = (new class {
        static int opCall(in int m) pure nothrow {
            if (m < 2)
                return m;
            else
                return opCall(m - 1) + opCall(m - 2);
        }
    })(n);
    return true;
}

void main() {
    foreach (n; [-1, 0, 1, 2, 3, 4, 5, 10]) {
        int r;
        if (fib(n, r))
            writefln("Fib(%d) = %d", n, r);
        else
            writefln("Fib(%d) = None", n);
    }
}
