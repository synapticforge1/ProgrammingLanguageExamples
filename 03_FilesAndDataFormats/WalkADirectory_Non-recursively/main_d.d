// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to walk rsc for .mp3 files and print sorted bare names. See ATTRIBUTION.md.
void main() {
    import std.stdio, std.file, std.algorithm, std.array, std.path;

    auto names = dirEntries("rsc", "*.mp3", SpanMode.shallow).map!(e => baseName(e.name)).array;
    names.sort();
    foreach (n; names)
        writeln(n);
}
