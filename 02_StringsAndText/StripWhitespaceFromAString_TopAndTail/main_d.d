// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.string, std.array;

void show(string s) {
    writeln("'", s.replace("\t", "\\t").replace("\r", "\\r").replace("\n", "\\n"), "'");
}

void main() {
    auto s = " \t \r \n String with spaces  \t  \r  \n  ";
    assert(s.stripLeft() == "String with spaces  \t  \r  \n  ");
    assert(s.stripRight() == " \t \r \n String with spaces");
    assert(s.strip() == "String with spaces");
    show(s);
    show(s.stripLeft());
    show(s.stripRight());
    show(s.strip());
}
