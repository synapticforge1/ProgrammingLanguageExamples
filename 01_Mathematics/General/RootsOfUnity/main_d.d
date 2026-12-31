// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output format (the list of main_py.py, n = 1 to 5, each value rounded to 14 significant digits with %.14g, D74). See ATTRIBUTION.md.
import std.stdio, std.range, std.algorithm, std.complex, std.format, std.array, std.string, std.math;

auto nthRoots(in int n) pure nothrow {
    return n.iota.map!(k => expi(PI * 2 * k / n));
}

// %.14g, plus ".0" on a whole number (Python's repr)
string fmt(double x) {
    auto s = format("%.14g", x);
    return (s.indexOf('.') < 0 && s.indexOf('e') < 0) ? s ~ ".0" : s;
}

void main() {
    foreach (immutable n; 1 .. 6) {
        string[] parts;
        foreach (k, z; n.nthRoots.array) {
            double r = z.re, i = z.im;
            if (abs(r) < 1e-6) r = 0;
            if (abs(i) < 1e-6) i = 0;
            if (k == 0) parts ~= "1";
            else if (i == 0) parts ~= fmt(r);
            else if (r == 0) parts ~= fmt(i) ~ "i";
            else parts ~= fmt(r) ~ " + " ~ fmt(i) ~ "i";
        }
        writeln("[", parts.join(", "), "]");
    }
}
