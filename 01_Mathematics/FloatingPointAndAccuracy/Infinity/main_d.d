// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;
import std.math : isInfinity, isFinite;

auto inf() {
    return typeof(1.5).infinity;
}

void show(double x) {
    writeln(isInfinity(x));
    writeln(isFinite(x));
    writeln(x < 0, " ", x > 0);
}

void main() {
    show(inf());
    show(-inf());
}
