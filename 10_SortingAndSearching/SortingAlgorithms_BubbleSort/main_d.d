// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.algorithm : swap;
import std.array : array;
import std.conv : to;
import std.string : join;
import std.algorithm : map;

T[] bubbleSort(T)(T[] data) pure nothrow
{
    foreach_reverse (n; 0 .. data.length)
    {
        bool swapped;
        foreach (i; 0 .. n)
            if (data[i] > data[i + 1]) {
                swap(data[i], data[i + 1]);
                swapped = true;
            }
        if (!swapped)
            break;
    }
    return data;
}


void main()
{
    auto array = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
    writeln(array.map!(to!string).join(" "));
    writeln(array.bubbleSort().map!(to!string).join(" "));
}
