// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to walk the fixture tree rsc/music and print the matches as sorted relative paths. See ATTRIBUTION.md.
void main() {
    import std.stdio, std.file, std.algorithm, std.array, std.string;

    // Recursive breadth-first scan (use SpanMode.depth for
    // a depth-first scan):
    auto found = dirEntries("rsc/music", "*.mp3", SpanMode.breadth)
        .map!(e => e.name["rsc/music/".length .. $].replace("\\", "/"))
        .array;
    found.sort();
    foreach (f; found)
        writeln(f);
}
