// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.
import std.stdio;

long interpolationSearch(const long[] a, long val) {
    long low = 0;
    long high = cast(long) a.length - 1;
    while (low <= high && val >= a[low] && val <= a[high]) {
        if (a[low] == a[high])
            return low; // val lies between two equal numbers, so it is that number
        immutable index = low + cast(long)(cast(double)(high - low) / (a[high] - a[low]) * (val - a[low]));
        if (a[index] == val)
            return index;
        if (a[index] < val)
            low = index + 1;
        else
            high = index - 1;
    }
    return -1;
}

void show(const long[] a, long val) {
    immutable index = interpolationSearch(a, val);
    if (index >= 0)
        writefln("%d: index %d", val, index);
    else
        writefln("%d: not in the list", val);
}

void main() {
    long[] numbers = [1, 2, 3, 4, 5, 6, 7, 8];
    writeln(numbers);
    foreach (val; [6, 1, 8, 0, 9])
        show(numbers, val);

    long[] primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
    writeln(primes);
    foreach (val; [2, 3, 13, 29, 31, 1, 12, 40])
        show(primes, val);

    long[] single = [4];
    writeln(single);
    show(single, 4);
}
