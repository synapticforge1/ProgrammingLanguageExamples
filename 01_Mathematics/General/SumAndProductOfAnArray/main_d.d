// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output. See ATTRIBUTION.md.
import std.stdio;

void main() {
    immutable array = [1, 2, 3, 4];

    int sum = 0;
    int prod = 1;

    foreach (x; array) {
        sum += x;
        prod *= x;
    }

    writeln(sum);
    writeln(prod);
}
