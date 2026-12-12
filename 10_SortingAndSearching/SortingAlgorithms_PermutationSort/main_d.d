// Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared test data and output format. See ATTRIBUTION.md.
import std.stdio, std.algorithm;
import std.array : array;
import std.conv : to;
import std.string : join;

void permutationSort(T)(T[] items) pure nothrow @safe @nogc {
    while (items.nextPermutation) {}
}

void main() {
    auto data = [4, 65, 2, -31, 0, 99, 2, 83];
    writeln(data.map!(to!string).join(" "));
    data.permutationSort;
    writeln(data.map!(to!string).join(" "));
}
