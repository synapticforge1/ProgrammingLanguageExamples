// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Triples1 is the RC select() template (its lazy-argument comprehension); Triples2 (a range pipeline) and
// Triples3 (filter a product) are added.
import std.stdio, std.meta, std.range, std.algorithm, std.array, std.format, std.conv;

TA[] select(TA, TI1, TC1, TI2, TC2, TI3, TC3, TP)
           (lazy TA mapper,

            ref TI1 iter1, TC1 items1,
            ref TI2 iter2, lazy TC2 items2,
            ref TI3 iter3, lazy TC3 items3,

            lazy TP where) {
  
  Appender!(TA[]) result;

  auto iters = AliasSeq!(iter1, iter2, iter3);

  foreach (el1; items1) {
    iter1 = el1;
    foreach (el2; items2) {
      iter2 = el2;
      foreach (el3; items3) {
        iter3 = el3;
        if (where())
          result ~= mapper();
      }
    }
  }

  AliasSeq!(iter1, iter2, iter3) = iters;

  return result.data;
}

void show(string label, int[][] ts) {
  writeln(label, ": [", ts.map!(t => format("(%d, %d, %d)", t[0], t[1], t[2])).join(", "), "]");
}

void main() {
  enum int n = 21;

  int x, y, z;
  // RC iterates y and z from x+1 and y+1 (strictly increasing); no triple has x == y or y == z, so the result is the same.
  auto r = select(
                    [x,y,z], 

                     x, iota(  1, n), 
                     y, iota(x+1, n), 
                     z, iota(y+1, n), 

                     x*x + y*y == z*z
                  );
  show("Triples1", r);

  auto r2 = iota(1, n).map!(a => iota(a, n).map!(b => iota(b, n).filter!(c => a*a + b*b == c*c).map!(c => [a, b, c]).array).join).join;
  show("Triples2", r2);

  int[][] r3;
  foreach (a; 1 .. n) foreach (b; 1 .. n) foreach (c; 1 .. n)
    if (a*a + b*b == c*c && a <= b && b <= c) r3 ~= [a, b, c];
  show("Triples3", r3);
}
