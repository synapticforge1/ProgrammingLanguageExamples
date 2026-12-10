// Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.array : array;
import std.algorithm : map;
import std.conv : to;
import std.string : join;

void sortArray(int[] a) {
    long b = 0, e = cast(long) a.length - 1;
    while (b <= e) {
        long nb = e, ne = b;
        for (long i = b; i < e; i++) {
            if (a[i] > a[i + 1]) {
                const t = a[i];
                a[i] = a[i + 1];
                a[i + 1] = t;
                ne = i;
            }
        }
        e = ne;
        for (long i = e - 1; i >= b; i--) {
            if (a[i] > a[i + 1]) {
                const t = a[i];
                a[i] = a[i + 1];
                a[i + 1] = t;
                nb = i;
            }
        }
        b = nb + 1;
    }
}

void show(const int[] a) {
    writeln(a.map!(to!string).array.join(" "));
}

void main() {
    int[] a = [7, 6, 5, 9, 8, 4, 3, 1, 2, 0];
    show(a);
    sortArray(a);
    show(a);
}
