// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
import std.algorithm : min;
import std.stdio : writefln, writeln;

long binarySearch(const long[] lys, long val) {
    long first = 0;
    long last = cast(long) lys.length - 1;
    long index = -1;
    while (first <= last && index == -1) {
        immutable mid = (first + last) / 2;
        if (lys[mid] == val)
            index = mid;
        else if (val < lys[mid])
            last = mid - 1;
        else
            first = mid + 1;
    }
    return index;
}

long exponentialSearch(const long[] lys, long val) {
    if (lys[0] == val)
        return 0;
    size_t index = 1;
    while (index < lys.length && lys[index] <= val)
        index *= 2;
    return binarySearch(lys[0 .. min(index, lys.length)], val);
}

void show(const long[] lys, long val) {
    immutable index = exponentialSearch(lys, val);
    if (index >= 0)
        writefln("%d: index %d", val, index);
    else
        writefln("%d: not in the list", val);
}

void main() {
    immutable long[] numbers = [1, 2, 3, 4, 5, 6, 7, 8];
    writeln(numbers);
    foreach (val; [3, 1, 8, 0, 9])
        show(numbers, val);

    immutable long[] primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
    writeln(primes);
    foreach (val; [2, 3, 13, 29, 31, 1, 12, 40])
        show(primes, val);
}
