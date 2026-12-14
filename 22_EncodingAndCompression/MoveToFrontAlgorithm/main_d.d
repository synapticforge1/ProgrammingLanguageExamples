// Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the current D compiler (do blocks, no countchars, no nothrow with contracts). See ATTRIBUTION.md.
import std.stdio, std.string, std.ascii, std.algorithm;

ptrdiff_t[] mtfEncoder(in string data) pure @safe
in {
    assert(data.all!(c => c >= 'a' && c <= 'z'));
} out(result) {
    assert(result.length == data.length);
    assert(result.all!(e => e >= 0 && e < lowercase.length));
} do {
    ubyte[lowercase.length] order = lowercase.representation;
    auto encoded = new typeof(return)(data.length);
    size_t i = 0;
    foreach (immutable b; data) {
        immutable j = encoded[i++] = order[].countUntil(b);
        bringToFront(order[0 .. j], order[j .. j + 1]);
    }
    return encoded;
}

string mtfDecoder(in ptrdiff_t[] encoded) pure @safe
in {
    assert(encoded.all!(e => e >= 0 && e < lowercase.length));
} out(result) {
    assert(result.length == encoded.length);
    assert(result.all!(c => c >= 'a' && c <= 'z'));
} do {
    ubyte[lowercase.length] order = lowercase.representation;
    auto decoded = new char[encoded.length];
    size_t i = 0;
    foreach (immutable code; encoded) {
        decoded[i++] = order[code];
        bringToFront(order[0 .. code], order[code .. code + 1]);
    }
    return decoded;
}

void main() {
    foreach (immutable word; ["broood", "bananaaa", "hiphophiphop"]) {
        immutable encoded = word.mtfEncoder;
        immutable decoded = encoded.mtfDecoder;
        writefln("%14s encodes to %s, decodes back to '%s'",
                 "'" ~ word ~ "'", encoded, decoded);
        assert(word == decoded);
    }
}
