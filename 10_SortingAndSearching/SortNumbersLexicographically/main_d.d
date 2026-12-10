// Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.algorithm : map, sort;
import std.array : array, join;
import std.conv : to;
import std.range : iota;
import std.stdio : writefln, writeln;

string[] lexOrder(int n) {
    int first = 1, last = n;
    if (n < 1) {
        first = n;
        last = 1;
    }
    auto strs = iota(first, last + 1).map!(i => i.to!string).array;
    strs.sort();
    return strs;
}

void main() {
    immutable int[5] numbers = [0, 5, 13, 21, -22];
    writeln("In lexicographical order:\n");
    foreach (n; numbers)
        writefln("%3d: [%s]", n, lexOrder(n).join(", "));
}
