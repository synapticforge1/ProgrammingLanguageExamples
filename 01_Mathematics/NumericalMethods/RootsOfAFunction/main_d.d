// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints what main_py.py prints: each step of the scan that hits a root or passes one. The bisection of each step is left out.
import std.stdio, std.math;

bool nearZero(T)(in T a, in T b = T.epsilon * 4) pure nothrow {
    return abs(a) <= b;
}

T[] findRoot(T)(immutable T function(in T) pure nothrow fi,
                in T start, in T end, in T step=T(0.001L)) {
    if (step.nearZero)
        writefln("WARNING: step size may be too small.");

    immutable dir = T(end > start ? 1.0 : -1.0);
    immutable step2 = (end > start) ? abs(step) : -abs(step);
    T[] result;
    bool sign = fi(start) > 0;
    for (T x = start; (x * dir) <= (end * dir); x += step2) {
        immutable T y = fi(x);
        if (y == 0 || (y > 0) != sign)
            result ~= x;
        sign = y > 0;
    }

    return result;
}

void report(T)(in T[] r, immutable T function(in T) pure nothrow f) {
    if (r.length) {
        foreach (const x; r) {
            if (f(x) == 0)
                writefln("Root found at %e", x);
            else
                writefln("Root found near %e", x);
        }
    } else
        writefln("No root found.");
}

void main() {
    // Note (x64, ARM, RISC-V): real, which the Rosetta Code solution uses, has 64 mantissa bits on x64 Linux and macOS, 113 on ARM
    // and RISC-V Linux and 53 on ARM macOS, which would move the steps, so double is used.
    static double f(in double x) pure nothrow {
        return x * x * x - (3 * x * x) + 2 * x;
    }

    findRoot!double(&f, -1.0, 3.0, 0.001).report!double(&f);
}
