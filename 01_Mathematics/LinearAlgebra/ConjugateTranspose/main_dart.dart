// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart has no printf, so fmtG writes C's "%g" (6 significant digits) by hand for the values here.
import 'dart:math' as math;

class Complex {
  final double re, im;
  const Complex(this.re, this.im);
  Complex conjugate() => Complex(re, -im);
  Complex plus(Complex b) => Complex(re + b.re, im + b.im);
  Complex times(Complex b) => Complex(re * b.re - im * b.im, re * b.im + im * b.re);
}

typedef Matrix = List<List<Complex>>;

String fmtG(double x, bool plus) {
  final sign = x.isNegative ? '-' : (plus ? '+' : '');
  final a = x.abs();
  if (a == 0.0) return '${sign}0';
  var t = a;
  var e = 0;
  while (t >= 10.0) {
    t /= 10.0;
    e++;
  }
  while (t < 1.0) {
    t *= 10.0;
    e--;
  }
  var body = a.toStringAsFixed(math.max(0, 5 - e));
  if (body.contains('.')) {
    body = body.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }
  return sign + body;
}

Matrix conjugateTranspose(Matrix m) =>
    List.generate(m[0].length, (i) => List.generate(m.length, (j) => m[j][i].conjugate()));

Matrix mmul(Matrix ma, Matrix mb) => List.generate(
    ma.length,
    (i) => List.generate(mb[0].length, (j) {
          var sum = const Complex(0, 0);
          for (var k = 0; k < mb.length; k++) {
            sum = sum.plus(ma[i][k].times(mb[k][j]));
          }
          return sum;
        }));

Matrix mi(int size) => List.generate(
    size, (i) => List.generate(size, (j) => i == j ? const Complex(1, 0) : const Complex(0, 0)));

bool allNearSame(List<Complex> vector, double eps) {
  final first = vector[0];
  return vector.skip(1).every((c) => (first.re - c.re).abs() < eps && (first.im - c.im).abs() < eps);
}

bool isEqual(List<Matrix> matrices, [double eps = 1e-14]) {
  if (!matrices.every((m) => m.length == matrices[0].length)) return false;
  if (!matrices.every((m) => m[0].length == matrices[0][0].length)) return false;
  for (var s = 0; s < matrices[0].length; s++) {
    for (var t = 0; t < matrices[0][0].length; t++) {
      if (!allNearSame(matrices.map((m) => m[s][t]).toList(), eps)) return false;
    }
  }
  return true;
}

bool isHermitian(Matrix m, Matrix ct) => isEqual([m, ct]);
bool isNormal(Matrix m, Matrix ct) => isEqual([mmul(m, ct), mmul(ct, m)]);
bool isUnitary(Matrix m, Matrix ct) {
  final mct = mmul(m, ct), ctm = mmul(ct, m);
  return isEqual([mct, ctm, mi(mct.length)]);
}

void printm(String comment, Matrix m) {
  print(comment);
  final fields = m.map((row) => row.map((c) => '${fmtG(c.re, false)}${fmtG(c.im, true)}j').toList()).toList();
  final width = fields.expand((r) => r).map((f) => f.length).reduce(math.max);
  for (final row in fields) {
    print(row.map((f) => f.padLeft(width)).join(', '));
  }
}

String yn(bool b) => b ? 'True' : 'False';

void main() {
  final x = math.sqrt(2) / 2;
  final matrices = <Matrix>[
    [
      [const Complex(3, 0), const Complex(2, 1)],
      [const Complex(2, -1), const Complex(1, 0)]
    ],
    [
      [const Complex(1, 0), const Complex(1, 0), const Complex(0, 0)],
      [const Complex(0, 0), const Complex(1, 0), const Complex(1, 0)],
      [const Complex(1, 0), const Complex(0, 0), const Complex(1, 0)]
    ],
    [
      [Complex(x, 0), Complex(x, 0), const Complex(0, 0)],
      [Complex(0, -x), Complex(0, x), const Complex(0, 0)],
      [const Complex(0, 0), const Complex(0, 0), const Complex(0, 1)]
    ],
  ];
  for (final matrix in matrices) {
    print('');
    printm('Matrix:', matrix);
    final ct = conjugateTranspose(matrix);
    printm('Its conjugate transpose:', ct);
    print('Hermitian? ${yn(isHermitian(matrix, ct))}.');
    print('Normal?    ${yn(isNormal(matrix, ct))}.');
    print('Unitary?   ${yn(isUnitary(matrix, ct))}.');
  }
}
