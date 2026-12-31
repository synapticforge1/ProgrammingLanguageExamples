// Rosetta Code: Find the intersection of two lines - https://rosettacode.org/wiki/Find_the_intersection_of_two_lines
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// one decimal on a whole number, like Python's repr (the result here is exactly 5.0)
String fmt(double x) => x.toString();

(double, double)? lineIntersect(double ax1, double ay1, double ax2, double ay2,
    double bx1, double by1, double bx2, double by2) {
  final d = (by2 - by1) * (ax2 - ax1) - (bx2 - bx1) * (ay2 - ay1);
  if (d == 0) return null;
  final uA = ((bx2 - bx1) * (ay1 - by1) - (by2 - by1) * (ax1 - bx1)) / d;
  final uB = ((ax2 - ax1) * (ay1 - by1) - (ay2 - ay1) * (ax1 - bx1)) / d;
  if (!(0 <= uA && uA <= 1 && 0 <= uB && uB <= 1)) return null;
  return (ax1 + uA * (ax2 - ax1), ay1 + uA * (ay2 - ay1));
}

void main() {
  final pt = lineIntersect(4, 0, 6, 10, 0, 3, 10, 7);
  if (pt == null) {
    print('None');
  } else {
    print('(${fmt(pt.$1)}, ${fmt(pt.$2)})');
  }
}
