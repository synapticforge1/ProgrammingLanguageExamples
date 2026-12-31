// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
import std.array : replicate;
import std.format, std.math, std.stdio;

// Note (x64, ARM): real, which the Rosetta Code solution uses, has 64 mantissa bits on x64 Linux and macOS but 53 on ARM macOS, so double keeps the digits the same.
double nthroot(in int n, in double A, in double p=0.001) pure nothrow {
    double[2] x = [A, A / n];
    while (abs(x[1] - x[0]) > p)
        x = [x[1], ((n - 1) * x[1] + A / (x[1] ^^ (n-1))) / n];
    return x[1];
}

string rootName(in int n) {
    switch (n) {
        case 1: return "identity";
        case 2: return "square root";
        case 3: return "cube root";
        default: return format("%dth root", n);
    }
}

void main() {
    immutable int[3][] inputs = [[10, 5, 34], [20, 10, 42], [30, 2, 5]]; // precision, n, x
    writeln("Nth Root:");
    writeln("-".replicate(50));
    foreach (t; inputs) {
        immutable precision = t[0], n = t[1], x = t[2];
        immutable desc = format("%s of %d at precision %d", rootName(n), x, precision);
        writefln("%-40s -> %.*f", desc, precision, nthroot(n, x, 1.0 / 10.0 ^^ precision));
    }
}
