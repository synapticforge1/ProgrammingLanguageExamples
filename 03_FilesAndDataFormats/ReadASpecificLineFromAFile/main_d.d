// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.file, std.string;

void main() {
    auto file_lines = readText("rsc/input.txt").splitLines();
    //file_lines becomes an array of strings, each line is one element
    if (file_lines.length < 7)
        writefln("There are only %d lines in the file", file_lines.length);
    else {
        auto line7 = file_lines[6].strip();
        writeln(line7.length ? "The seventh line is : " ~ line7 : "The seventh line is empty");
    }
}
