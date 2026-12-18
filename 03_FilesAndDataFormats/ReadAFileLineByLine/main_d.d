// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
    import std.stdio;
    import std.string : strip;

    foreach (line; "rsc/input.txt".File.byLine)
        line.strip.writeln;
}
