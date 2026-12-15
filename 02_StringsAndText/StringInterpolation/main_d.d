// Rosetta Code: String interpolation (included) - https://rosettacode.org/wiki/String_interpolation_(included)
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
    import std.stdio, std.string;

    "Mary had a %s lamb.".format("little").writeln;
}
