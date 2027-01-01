// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
import std.algorithm : min;
import std.stdio : writefln, writeln;

long fibonacciSearch(const long[] lys, long val) {
    immutable n = cast(long) lys.length;
    long fibMMinus2 = 0;
    long fibMMinus1 = 1;
    long fibM = fibMMinus1 + fibMMinus2;
    while (fibM < n) {
        fibMMinus2 = fibMMinus1;
        fibMMinus1 = fibM;
        fibM = fibMMinus1 + fibMMinus2;
    }
    long index = -1;
    while (fibM > 1) {
        immutable i = min(index + fibMMinus2, n - 1);
        if (lys[i] < val) {
            fibM = fibMMinus1;
            fibMMinus1 = fibMMinus2;
            fibMMinus2 = fibM - fibMMinus1;
            index = i;
        } else if (lys[i] > val) {
            fibM = fibMMinus2;
            fibMMinus1 = fibMMinus1 - fibMMinus2;
            fibMMinus2 = fibM - fibMMinus1;
        } else {
            return i;
        }
    }
    if (fibMMinus1 != 0 && index < n - 1 && lys[index + 1] == val)
        return index + 1;
    return -1;
}

void show(const long[] lys, long val) {
    immutable index = fibonacciSearch(lys, val);
    if (index >= 0)
        writefln("%d: index %d", val, index);
    else
        writefln("%d: not in the list", val);
}

void main() {
    immutable long[] numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];
    writeln(numbers);
    foreach (val; [6, 1, 11, 0, 12])
        show(numbers, val);

    immutable long[] primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
    writeln(primes);
    foreach (val; [2, 3, 13, 29, 31, 1, 12, 40])
        show(primes, val);
}
