// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A complex number is a (real, imaginary) pair of doubles, as Dart has no complex type.
bool isint(double re, [double im = 0]) =>
    im == 0 && re.isFinite && re == re.floorToDouble();

String py(bool b) => b ? 'True' : 'False';

void main() {
  final list = [
    [1.0, 0.0], [2.0, 0.0], [3.0, 0.0], [4.1, 0.0], [3.0, 4.0], [5.6, 0.0]
  ];
  print('[${list.map((c) => py(isint(c[0], c[1]))).join(', ')}]');

  print(py(isint(25.000000)));
  print(py(isint(24.999999)));
  print(py(isint(25.000100)));
  print(py(isint(-2.1e120)));
  print(py(isint(-5e-2)));
  print(py(isint(double.nan)));
  print(py(isint(double.infinity)));
  print(py(isint(5.0, 0.0)));
  print(py(isint(5, -5)));
}
