// Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.array, std.range, std.conv;

T[] mergeSorted(T)(in T[] D) /*pure nothrow @safe*/ {
    if (D.length < 2)
        return D.dup;
    return [D[0 .. $ / 2].mergeSorted, D[$ / 2 .. $].mergeSorted]
           .nWayUnion.array;
}

void main() {
    auto a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
    writeln(a.map!(to!string).join(" "));
    writeln(a.mergeSorted.map!(to!string).join(" "));
}
