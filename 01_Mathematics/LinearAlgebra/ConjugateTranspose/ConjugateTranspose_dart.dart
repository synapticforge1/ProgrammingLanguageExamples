import 'dart:math' as math;

List<List<Complex>> conjugateTranspose(List<List<Complex>> m) {
  return List.generate(
      m[0].length, (i) => List.generate(m.length, (j) => m[j][i].conjugate()));
}

List<List<Complex>> mmul(List<List<Complex>> ma, List<List<Complex>> mb) {
  return List.generate(
      ma.length,
      (i) => List.generate(
          mb[0].length,
          (j) => List.generate(ma[0].length, (k) => ma[i][k] * mb[k][j])
              .reduce((value, element) => value + element)));
}

List<List<Complex>> mi(int size) {
  return List.generate(
      size,
      (i) =>
          List.generate(size, (j) => i == j ? Complex(1, 0) : Complex(0, 0)));
}

bool _allSame(List vector) {
  var first = vector[0];
  return vector.every((i) => i == first);
}

bool _allNearSame(List<Complex> vector, [double eps = 1e-14]) {
  var first = vector[0];
  return vector.every((i) =>
      (first.real - i.real).abs() < eps &&
      (first.imaginary - i.imaginary).abs() < eps);
}

bool isequal(List<List<List<Complex>>> matrices, [double eps = 1e-14]) {
  var x = matrices.map((m) => m.length).toList();
  if (!_allSame(x)) return false;
  var y = matrices.map((m) => m[0].length).toList();
  if (!_allSame(y)) return false;
  for (var s = 0; s < x[0]; s++) {
    for (var t = 0; t < y[0]; t++) {
      if (!_allNearSame(matrices.map((m) => m[s][t]).toList(), eps))
        return false;
    }
  }
  return true;
}

bool ishermitian(List<List<Complex>> m, List<List<Complex>> ct) {
  return isequal([m, ct]);
}

bool isnormal(List<List<Complex>> m, List<List<Complex>> ct) {
  return isequal([mmul(m, ct), mmul(ct, m)]);
}

bool isunitary(List<List<Complex>> m, List<List<Complex>> ct) {
  var mct = mmul(m, ct);
  var ctm = mmul(ct, m);
  var ident = mi(mct.length);
  return isequal([mct, ctm, ident]);
}

void printm(String comment, List<List<Complex>> m) {
  print(comment);
  var fields = m
      .map((row) => row
          .map((f) =>
              '${f.real.toStringAsFixed(3)}${f.imaginary >= 0 ? '+' : ''}${f.imaginary.toStringAsFixed(3)}j')
          .toList())
      .toList();
  var width = fields.expand((row) => row).map((f) => f.length).reduce(math.max);
  var lines = fields
      .map((row) => row.map((f) => f.padLeft(width)).join(', '))
      .join('\n');
  print(lines);
}

class Complex {
  final double real;
  final double imaginary;

  Complex(this.real, this.imaginary);

  Complex operator +(Complex other) =>
      Complex(real + other.real, imaginary + other.imaginary);
  Complex operator *(Complex other) => Complex(
      real * other.real - imaginary * other.imaginary,
      real * other.imaginary + imaginary * other.real);
  Complex conjugate() => Complex(real, -imaginary);

  @override
  String toString() =>
      '${real.toStringAsFixed(3)}${imaginary >= 0 ? '+' : ''}${imaginary.toStringAsFixed(3)}j';
}

void main() {
  var matrices = [
    [
      [Complex(3.0, 0.0), Complex(2.0, 1.0)],
      [Complex(2.0, -1.0), Complex(1.0, 0.0)]
    ],
    [
      [Complex(1.0, 0.0), Complex(1.0, 0.0), Complex(0.0, 0.0)],
      [Complex(0.0, 0.0), Complex(1.0, 0.0), Complex(1.0, 0.0)],
      [Complex(1.0, 0.0), Complex(0.0, 0.0), Complex(1.0, 0.0)]
    ],
    [
      [
        Complex(math.sqrt(2) / 2, 0.0),
        Complex(math.sqrt(2) / 2, 0.0),
        Complex(0.0, 0.0)
      ],
      [
        Complex(0.0, math.sqrt(2) / 2),
        Complex(0.0, -math.sqrt(2) / 2),
        Complex(0.0, 0.0)
      ],
      [Complex(0.0, 0.0), Complex(0.0, 0.0), Complex(0.0, 1.0)]
    ]
  ];

  for (var matrix in matrices) {
    printm('\nMatrix:', matrix);
    var ct = conjugateTranspose(matrix);
    printm('Its conjugate transpose:', ct);
    print('Hermitian? ${ishermitian(matrix, ct)}.');
    print('Normal?    ${isnormal(matrix, ct)}.');
    print('Unitary?   ${isunitary(matrix, ct)}.');
  }
}
