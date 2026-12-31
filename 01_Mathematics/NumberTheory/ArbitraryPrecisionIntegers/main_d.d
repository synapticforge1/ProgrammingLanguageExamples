// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared output (main_py.py's line). See ATTRIBUTION.md.
void main() {
  import std.stdio, std.bigint, std.conv;

  auto s = text(5.BigInt ^^ 4 ^^ 3 ^^ 2);
  writefln("5**4**3**2 = %s...%s and has %d digits", s[0..20], s[$-20..$], s.length);
}
