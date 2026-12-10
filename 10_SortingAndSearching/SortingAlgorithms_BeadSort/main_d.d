// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared test data and output. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.range, std.conv, std.array;

auto beadSort(int[] l) pure /*nothrow @nogc*/ {
   auto columns(R)(R m) pure /*nothrow*/ @safe /*@nogc*/ {
       int[][] r;
       foreach (i; 0 .. reduce!max(map!walkLength(m))) {
           r.length += 1;
           foreach (sub; m)
               if (sub.length > i)
                   r[$-1] ~= 0;
       }
       return r;
   }
   auto m = map!"new int[a]"(l);
   return map!walkLength(columns(columns(m)));
}

string show(R)(R r) {
   return r.map!(to!string).join(" ");
}

void main() {
   auto x = [5, 3, 1, 7, 4, 1, 1, 20];
   writeln(show(x));
   // beadSort returns the sorted values largest first, so reverse them
   writeln(show(beadSort(x).array.retro));
}
