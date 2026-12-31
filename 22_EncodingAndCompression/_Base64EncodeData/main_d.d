// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (reads the saved rsc/favicon.ico instead of fetching it). See ATTRIBUTION.md.
void main() {
    import std.stdio, std.base64, std.file, std.string;

    const f = cast(const(ubyte)[]) "rsc/favicon.ico".read;
    Base64.encode(f).writeln;
}
