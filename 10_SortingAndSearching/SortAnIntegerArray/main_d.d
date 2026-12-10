// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.array, std.conv;

void show(int[] data) {
    writeln(data.map!(to!string).join(" "));
}

void main() {
    auto data = [2, 4, 3, 1, 2];
    show(data);
    data.sort(); // in-place
    assert(data == [1, 2, 2, 3, 4]);
    show(data);
}
