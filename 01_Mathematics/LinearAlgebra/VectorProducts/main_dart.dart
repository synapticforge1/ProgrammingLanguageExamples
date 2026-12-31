// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
List<int> crossp(List<int> a, List<int> b) {
  if (a.length != 3 || b.length != 3) {
    throw ArgumentError('For 3D vectors only');
  }
  return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
}

int dotp(List<int> a, List<int> b) {
  if (a.length != b.length) {
    throw ArgumentError('Vector sizes must match');
  }
  var sum = 0;
  for (var i = 0; i < a.length; i++) {
    sum += a[i] * b[i];
  }
  return sum;
}

int scalartriplep(List<int> a, List<int> b, List<int> c) => dotp(a, crossp(b, c));

List<int> vectortriplep(List<int> a, List<int> b, List<int> c) => crossp(a, crossp(b, c));

String show(List<int> v) => '(${v.join(', ')})';

void main() {
  final a = [3, 4, 5];
  final b = [4, 3, 5];
  final c = [-5, -12, -13];
  print('a = ${show(a)};  b = ${show(b)};  c = ${show(c)}');
  print('a . b = ${dotp(a, b)}');
  print('a x b = ${show(crossp(a, b))}');
  print('a . (b x c) = ${scalartriplep(a, b, c)}');
  print('a x (b x c) = ${show(vectortriplep(a, b, c))}');
}
