// Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for LDC 1.43 (no foreach ref index) and the shared test data. See ATTRIBUTION.md.
import std.stdio;

void shellSort(T)(T[] seq) pure nothrow {
    int inc = cast(int) seq.length / 2;
    while (inc) {
        foreach (k; inc .. seq.length) {
            auto el = seq[k];
            size_t i = k;
            while (i >= inc && seq[i - inc] > el) {
                seq[i] = seq[i - inc];
                i -= inc;
            }
            seq[i] = el;
        }
        inc = (inc == 2) ? 1 : cast(int)(inc * 5.0 / 11);
    }
}

void show(int[] a) {
    foreach (i, v; a) {
        if (i > 0) write(" ");
        write(v);
    }
    writeln();
}

void main() {
    auto data = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
    show(data);
    shellSort(data);
    show(data);
}
