// Rosetta Code: String prepend - https://rosettacode.org/wiki/String_prepend
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

void main() {
    string s = "12345678";
    s = "0" ~ s;
    writeln(s);
}
