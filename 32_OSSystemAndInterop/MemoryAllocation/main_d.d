// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import core.stdc.stdlib : malloc, calloc, realloc, free;
import std.stdio : writefln, writeln;

enum int nInts = 10; // Compile-time constant.

void main() {
    // C heap, memory not initialized:
    auto ptr1 = cast(int*) malloc(nInts * int.sizeof);
    if (ptr1 == null) return;
    int total = 0;
    foreach (i; 0 .. nInts) {
        ptr1[i] = i * i;
        total += ptr1[i];
    }
    writefln("heap: %d ints filled with i*i, sum = %d", nInts, total);

    // Increase the space for one more integer; the old content is kept:
    ptr1 = cast(int*) realloc(ptr1, (nInts + 1) * int.sizeof);
    if (ptr1 == null) return;
    ptr1[nInts] = 100;
    total = 0;
    foreach (i; 0 .. nInts + 1) total += ptr1[i];
    writefln("heap: grown to %d ints, last = %d, sum = %d", nInts + 1, ptr1[nInts], total);

    // calloc allocates on the heap and zeros the memory; a slice views it:
    auto ptr2 = cast(int*) calloc(nInts, int.sizeof);
    if (ptr2 == null) return;
    auto slice1 = ptr2[0 .. nInts];
    total = 0;
    foreach (x; slice1) total += x;
    writefln("heap: zeroed %d ints, sum = %d", nInts, total);

    // Static array: on the stack
    int[nInts] onstack;
    total = 0;
    foreach (i, ref x; onstack) {
        x = cast(int) i * 3;
        total += x;
    }
    writefln("stack: %d ints filled with i*3, sum = %d", nInts, total);

    free(ptr2);
    free(ptr1);
    writeln("released");
}
