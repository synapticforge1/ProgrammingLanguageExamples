// Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.array, std.traits, std.range, std.conv;

enum AreSortableArrayItems(T) = isMutable!T &&
                                __traits(compiles, T.init < T.init) &&
                                !isNarrowString!(T[]);

void selectionSort(T)(T[] data) if (AreSortableArrayItems!T) {
    foreach (immutable i, ref d; data)
        data.drop(i).minPos[0].swap(d);
}

void main() {
    auto a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
    writeln(a.map!(to!string).join(" "));
    a.selectionSort;
    writeln(a.map!(to!string).join(" "));
}
