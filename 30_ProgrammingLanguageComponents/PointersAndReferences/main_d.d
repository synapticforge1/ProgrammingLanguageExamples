// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

class Cell { int value; this(int v) { value = v; } }

void foo(string s) { writeln(s); }

void main() {
    auto d = new Cell(10); // classes are by reference
    writeln(d.value);

    void function(string)[] b = [&foo]; // a function pointer in an array
    b[0]("foo");

    // Take the address of 'var' and placing it in a pointer:
    int var = 3;
    int* ptr = &var;
    writefln("var = %d, *pointer = %d", var, *ptr);
    *ptr = 42;
    writefln("after *pointer = 42: var = %d", var);
    int other = 7;
    ptr = &other;
    writefln("pointer rebound to other: *pointer = %d", *ptr);

    // Take the pointer to the first item of an array:
    int[4] data = [1, 2, 3, 7];
    auto p2 = data.ptr;
    writefln("element 4 through an array pointer: %d", p2[3]);

    auto x = new Cell(0);
    auto alias_ = x;
    x.value = 5;
    writefln("alias of an object sees the change: %d", alias_.value);

    int[] arr = [1, 2, 3];
    int[] same = arr; // a slice is a length-pointer pair
    arr[0] = 99;
    int[] copy = arr.dup;
    arr[1] = 77;
    writefln("arr = %(%d %), alias = %(%d %), copy = %(%d %)", arr, same, copy);

    ptr = null;
    writefln("pointer is null: %s", ptr is null);
}
