// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
struct Point {
  double x;
  double y;
}

void main() {
  Point p = { 1.0, 2.5 };
  print("x=%.1f, y=%.1f\n", p.x, p.y);
}
