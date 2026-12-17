// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;
import std.variant;

void show(Variant example1, double example2, bool example3, string example4) {
    writefln("%s %.1f %s %s", example1, example2, example3 ? "True" : "False", example4);
}

void main() {
    Variant example1 = 3;       // RC: float bite = 36.321;
    double example2 = 3.0;
    bool example3 = true;
    string example4 = "hello";
    show(example1, example2, example3, example4);

    example1 = "goodbye";       // a Variant can hold a value of another type
    show(example1, example2, example3, example4);
}
