// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

void main() {
    foreach (s; ["knights", "socks", "brooms"]) {
        // strip first character, strip last character, strip both
        writefln("['%s', '%s', '%s']", s[1 .. $], s[0 .. $ - 1], s[1 .. $ - 1]);
    }
}
