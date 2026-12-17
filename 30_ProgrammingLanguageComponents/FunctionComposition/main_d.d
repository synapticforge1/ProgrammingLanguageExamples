// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;
import std.math : sin, asin, cos, acos, pow;
import std.format : format;

T delegate(S) compose(T, U, S)(in T delegate(U) f,
                               in U delegate(S) g) {
    return s => f(g(s));
}

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros
string shortest(double x) {
    return format("%.14g", x);
}

void main() {
    double delegate(double) sin_asin = compose((double x) => sin(x), (double x) => asin(x));
    double delegate(double) cos_acos = compose((double x) => cos(x), (double x) => acos(x));
    double delegate(double) cube_root = compose((double x) => pow(x, 3.0), (double x) => pow(x, 1.0 / 3.0));
    writeln("[", shortest(sin_asin(0.5)), ", ", shortest(cos_acos(0.5)), ", ", shortest(cube_root(0.5)), "]");
}
