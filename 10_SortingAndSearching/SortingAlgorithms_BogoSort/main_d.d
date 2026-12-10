// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.random, std.conv, std.array;

void bogoSort(T)(T[] data) {
    while (!isSorted(data))
        randomShuffle(data);
}

void main() {
    auto array = [4, 2, 5, 1, 3, 2];
    writeln(array.map!(to!string).join(" "));
    bogoSort(array);
    writeln(array.map!(to!string).join(" "));
}
