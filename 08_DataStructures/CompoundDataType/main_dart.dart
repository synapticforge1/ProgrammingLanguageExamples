// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Point<T> {
  T x;
  T y;

  Point(this.x, this.y);
}

void main() {
  var p = Point<double>(1.0, 2.5); // p is of type Point<double>
  print('x=${p.x}, y=${p.y}');
}
