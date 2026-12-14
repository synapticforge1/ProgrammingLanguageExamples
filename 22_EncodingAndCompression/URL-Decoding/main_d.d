// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.uri;

void main() {
    foreach (s; ["http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35"])
        writeln(decodeComponent(s));
}
