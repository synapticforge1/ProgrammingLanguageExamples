// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
import std.stdio;
import std.conv : to;

void nsieve(int n) {
    int count = 0;
    auto flags = new bool[n];
    foreach (i; 2 .. n) {
        if (!flags[i]) {
            count++;
            for (int j = i << 1; j < n; j += i) flags[j] = true;
        }
    }
    writefln("Primes up to %8d %8d", n, count);
}

void main(string[] args) {
    int n = args.length > 1 ? args[1].to!int : 4;
    foreach (i; 0 .. 3) nsieve(10000 << (n - i));
}
