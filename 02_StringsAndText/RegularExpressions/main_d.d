// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
    import std.stdio, std.regex;

    immutable s = "This is a string";

    // Test.
    if (s.match("string$"))
        "Ends with string.".writeln;

    // Substitute.
    s.replace(" a ".regex, " another ").writeln;
}
