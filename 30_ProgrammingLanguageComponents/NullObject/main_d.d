// Rosetta Code: Null object - https://rosettacode.org/wiki/Null_object
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

class K {}

void main() {
    K k;
    if (k is null)
        writeln("x is None");
}
