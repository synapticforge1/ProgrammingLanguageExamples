// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.algorithm;
import std.array : array;
import std.conv : to;
import std.string : join;

void countingSort(int[] array, in int min, in int max)
pure nothrow {
    auto count = new int[max - min + 1];
    foreach (number; array)
        count[number - min]++;

    size_t z = 0;
    foreach (i; min .. max + 1)
        while (count[i - min] > 0) {
            array[z] = i;
            z++;
            count[i - min]--;
        }
}

void show(const int[] a) {
    writeln(a.map!(to!string).join(" "));
}

void main() {
    auto data = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
    show(data);

    int dataMin = reduce!min(data);
    int dataMax = reduce!max(data);
    countingSort(data, dataMin, dataMax);
    assert(isSorted(data));
    show(data);
}
