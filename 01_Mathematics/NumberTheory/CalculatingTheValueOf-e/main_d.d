// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output format (the computed e and std.math.E, each rounded to 14 significant digits with %.14g, D74). See ATTRIBUTION.md.
import std.math;
import std.stdio;

enum EPSILON = 1.0e-15;

void main() {
    ulong fact = 1;
    double e = 2.0;
    double e0;
    int n = 2;
    do {
        e0 = e;
        fact *= n++;
        e += 1.0 / fact;
    } while (abs(e - e0) >= EPSILON);
    writefln("Computed e = %.14g", e);
    writefln("Real e = %.14g", E);
}
