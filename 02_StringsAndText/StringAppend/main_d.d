// Rosetta Code: String append - https://rosettacode.org/wiki/String_append
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

void main() {
    string s = "12345678";
    s ~= "9!";
    writeln(s);
}
