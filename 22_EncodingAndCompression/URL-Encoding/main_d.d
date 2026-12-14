// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (encodeComponent keeps "-_.!~*'()", so those are escaped too). See ATTRIBUTION.md.
import std.stdio, std.uri, std.array, std.format;

void main() {
    foreach (url; ["http://foo bar/", "Hello, World! ~-._*'()+ é€"]) {
        auto s = encodeComponent(url);
        foreach (c; "-_.!~*'()")
            s = s.replace([c], format("%%%02X", c));
        writeln(s);
    }
}
