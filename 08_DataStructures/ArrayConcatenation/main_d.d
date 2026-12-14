// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio: writeln;

void main() {
    int[] a = [1, 2, 3, 4, 5];
    int[] b = [6, 6, 6, 6, 6];

    writeln(a, " ~ ", b, " => ", a ~ b);
}
