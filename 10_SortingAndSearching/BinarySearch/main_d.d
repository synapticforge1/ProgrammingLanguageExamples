// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared test data and output (index results). See ATTRIBUTION.md.
import std.stdio, std.array, std.range, std.traits;

/// Recursive. Returns the index of x in data, or -1.
long binarySearch(R, T)(R data, in T x, long offset = 0) pure nothrow @nogc
if (isRandomAccessRange!R && is(Unqual!T == Unqual!(ElementType!R))) {
    if (data.empty)
        return -1;
    immutable i = data.length / 2;
    immutable mid = data[i];
    if (mid > x)
        return data[0 .. i].binarySearch(x, offset);
    if (mid < x)
        return data[i + 1 .. $].binarySearch(x, offset + i + 1);
    return offset + i;
}

/// Iterative. Returns the index of x in data, or -1.
long binarySearchIt(R, T)(R data, in T x) pure nothrow @nogc
if (isRandomAccessRange!R && is(Unqual!T == Unqual!(ElementType!R))) {
    long offset = 0;
    while (!data.empty) {
        immutable i = data.length / 2;
        immutable mid = data[i];
        if (mid > x)
            data = data[0 .. i];
        else if (mid < x) {
            data = data[i + 1 .. $];
            offset += i + 1;
        } else
            return offset + i;
    }
    return -1;
}

void report(int x, long i) {
    if (i >= 0)
        writefln("%d is at index %d.", x, i);
    else
        writefln("%d is not found.", x);
}

void main() {
    auto items = [-31, 0, 1, 2, 2, 4, 65, 83, 99, 782].assumeSorted;
    report(2, items.binarySearchIt(2));
    report(782, items.binarySearchIt(782));
    report(5, items.binarySearch(5));
    report(-31, items.binarySearch(-31));
}
