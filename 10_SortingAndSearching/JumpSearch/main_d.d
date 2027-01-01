// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.
import std.algorithm : min;
import std.math : sqrt;
import std.stdio;

long jumpSearch(const long[] a, long val) {
    immutable long length = a.length;
    immutable jump = cast(long) sqrt(cast(double) length);
    long left = 0, right = 0;
    while (left < length && a[left] <= val) {
        right = min(length - 1, left + jump);
        if (a[left] <= val && a[right] >= val)
            break;
        left += jump;
    }
    if (left >= length || a[left] > val)
        return -1;
    right = min(length - 1, right);
    for (long i = left; i <= right && a[i] <= val; i++) {
        if (a[i] == val)
            return i;
    }
    return -1;
}

void show(const long[] a, long val) {
    immutable index = jumpSearch(a, val);
    if (index >= 0)
        writefln("%d: index %d", val, index);
    else
        writefln("%d: not in the list", val);
}

void main() {
    long[] numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9];
    writeln(numbers);
    foreach (val; [5, 1, 9, 0, 10])
        show(numbers, val);

    long[] primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
    writeln(primes);
    foreach (val; [2, 3, 13, 29, 31, 1, 12, 40])
        show(primes, val);
}
