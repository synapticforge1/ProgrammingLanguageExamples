// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to a complete program. See ATTRIBUTION.md.
import std.stdio;

void main() {
    int i;
    writeln(i.sizeof);         // print 4
    int[13] ints1;              // static integer array of length 13
    writeln(ints1.sizeof);     // print 52
    int[] ints2 = new int[13];  // dynamic integer array, variable length, currently 13
    writeln(ints2.sizeof);     // print 16 on 64-bit, all dynamic arrays have this size
    writeln(ints2.length);     // print 13, length is the number of allocated elements
}
