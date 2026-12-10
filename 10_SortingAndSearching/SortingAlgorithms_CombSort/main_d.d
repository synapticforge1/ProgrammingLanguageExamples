// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared test data and output format. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.conv, std.array;

void combSort(T)(T[] input) pure nothrow @safe @nogc {
    int gap = cast(int)input.length;
    bool swaps = true;

    while (gap > 1 || swaps) {
        gap = max(1, cast(int)(gap / 1.2473));
        swaps = false;
        foreach (immutable i; 0 .. input.length - gap)
            if (input[i] > input[i + gap]) {
                input[i].swap(input[i + gap]);
                swaps = true;
            }
    }
}

void show(const int[] a) {
    writeln(a.map!(to!string).join(" "));
}

void main() {
    auto data = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
    show(data);
    data.combSort;
    show(data);
}
