// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to list the current folder. See ATTRIBUTION.md.
void main() {
    import std.stdio, std.file, std.path, std.array, std.algorithm;

    foreach (const string path; dirEntries(".", SpanMode.shallow).array.sort!((a, b) => a.baseName < b.baseName))
        path.baseName.writeln;
}
