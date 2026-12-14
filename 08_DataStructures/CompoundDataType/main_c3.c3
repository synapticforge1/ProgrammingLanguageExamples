// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Point
{
  double x;
  double y;
}

fn void main()
{
  Point p = { 1.0, 2.5 };
  io::printfn("x=%.1f, y=%.1f", p.x, p.y);
}
