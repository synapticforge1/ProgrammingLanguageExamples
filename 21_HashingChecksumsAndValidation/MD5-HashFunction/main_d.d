// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The hash comes from the standard library (std.digest.md).
void main() {
    import std.stdio, std.digest.md;

    auto txt = "Hello, World!";
    writefln("Original Text: %s", txt);
    writefln("MD5 Hash:      %-(%02x%)", txt.md5Of);
}
