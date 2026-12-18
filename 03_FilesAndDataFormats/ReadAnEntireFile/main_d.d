// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.file: read, readText;
import std.stdio: writeln;

void main() {
    // To read a whole file into a dynamic array of unsigned bytes:
    auto data = cast(ubyte[])read("rsc/input.txt");

    // To read a whole file into a validated UTF-8 string:
    string txt = readText("rsc/input.txt");
    writeln(txt);
}
