// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
    import std.stdio, std.conv, std.algorithm, std.array;
    int nRow = 4, nCol = 5;  // read with readln on the RC page

    auto array = new int[][](nRow, nCol);
    foreach (i, ref row; array)
        foreach (j, ref e; row)
            e = cast(int)(1 + i + j);

    foreach (row; array)
        writeln("[ ", row.map!(to!string).join(", "), " ]");
}
