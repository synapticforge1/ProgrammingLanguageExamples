// Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

double series(double function(int) func, int end, int start = 1) {
    double sum = 0;
    foreach (i; start .. end + 1)
        sum += func(i);
    return sum;
}

void main() {
    writefln("%.14f", series((int n) => 1.0 / (n ^^ 2), 1_000));
}
