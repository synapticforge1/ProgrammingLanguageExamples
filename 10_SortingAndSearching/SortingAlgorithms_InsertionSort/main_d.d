// Rosetta Code: Sorting algorithms/Insertion sort - https://rosettacode.org/wiki/Sorting_algorithms/Insertion_sort
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void insertionSort(T)(T[] data) pure nothrow @safe @nogc {
    foreach (immutable i, value; data[1 .. $]) {
        auto j = i + 1;
        for ( ; j > 0 && value < data[j - 1]; j--)
            data[j] = data[j - 1];
        data[j] = value;
    }
}

void main() {
    import std.stdio;
    auto items = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
    writefln("%(%d %)", items);
    items.insertionSort;
    writefln("%(%d %)", items);
}
