// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Cell { int value; }

fn void foo(String s) { io::printn(s); }

alias Fn = fn void(String);

fn void main() {
    Cell d = { 10 };
    Cell* dp = &d;
    io::printfn("%d", dp.value);

    Fn[1] b = { &foo }; // a function pointer in an array
    b[0]("foo");

    int v = 3;
    int* pointer = &v;
    io::printfn("var = %d, *pointer = %d", v, *pointer);
    *pointer = 42;
    io::printfn("after *pointer = 42: var = %d", v);
    int other = 7;
    pointer = &other;
    io::printfn("pointer rebound to other: *pointer = %d", *pointer);

    int[4] array = { 1, 2, 3, 7 };
    pointer = &array;
    io::printfn("element 4 through an array pointer: %d", pointer[3]);

    Cell x = { 0 };
    Cell* al = &x;
    x.value = 5;
    io::printfn("alias of an object sees the change: %d", al.value);

    int[3] arr = { 1, 2, 3 };
    int[3]* same = &arr;
    arr[0] = 99;
    int[3] copy = arr;
    arr[1] = 77;
    io::printfn("arr = %d %d %d, alias = %d %d %d, copy = %d %d %d", arr[0], arr[1], arr[2],
        (*same)[0], (*same)[1], (*same)[2], copy[0], copy[1], copy[2]);

    pointer = null;
    io::printfn("pointer is null: %s", pointer == null);
}
