// Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.
void main() {
  final height = [
    1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63, //
    1.65, 1.68, 1.70, 1.73, 1.75, 1.78, 1.80, 1.83,
  ];
  final weight = [
    52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93, //
    61.29, 63.11, 64.47, 66.28, 68.10, 69.92, 72.19, 74.46,
  ];

  final x = [for (final h in height) [1.0, h, h * h]];
  final y = [for (final w in weight) [w]];

  final xt = transpose(x);
  final xtx = matrixMultiply(xt, x);
  final xtxInv = inverse(xtx);
  final xtxInvXt = matrixMultiply(xtxInv, xt);
  final result = matrixMultiply(xtxInvXt, y);

  print('[${result.expand((row) => row).map((b) => b.toStringAsFixed(4)).join(' ')}]');
}

List<List<double>> transpose(List<List<double>> matrix) =>
    [for (var i = 0; i < matrix[0].length; i++) [for (final row in matrix) row[i]]];

List<List<double>> matrixMultiply(List<List<double>> a, List<List<double>> b) {
  final result = List.generate(a.length, (_) => List.filled(b[0].length, 0.0));
  for (var i = 0; i < a.length; i++) {
    for (var j = 0; j < b[0].length; j++) {
      for (var k = 0; k < b.length; k++) {
        result[i][j] += a[i][k] * b[k][j];
      }
    }
  }
  return result;
}

List<List<double>> inverse(List<List<double>> matrix) {
  final n = matrix.length;
  final augmented = [
    for (var i = 0; i < n; i++) [...matrix[i], for (var j = 0; j < n; j++) i == j ? 1.0 : 0.0],
  ];

  // Gaussian elimination
  for (var i = 0; i < n; i++) {
    var maxElement = augmented[i][i].abs();
    var maxRow = i;
    for (var k = i + 1; k < n; k++) {
      if (augmented[k][i].abs() > maxElement) {
        maxElement = augmented[k][i].abs();
        maxRow = k;
      }
    }

    final row = augmented[i];
    augmented[i] = augmented[maxRow];
    augmented[maxRow] = row;

    for (var k = i + 1; k < n; k++) {
      final factor = augmented[k][i] / augmented[i][i];
      for (var j = i; j < 2 * n; j++) {
        augmented[k][j] -= factor * augmented[i][j];
      }
    }
  }

  // Back substitution
  for (var i = n - 1; i >= 0; i--) {
    for (var j = i - 1; j >= 0; j--) {
      final factor = augmented[j][i] / augmented[i][i];
      for (var k = 2 * n - 1; k >= i; k--) {
        augmented[j][k] -= factor * augmented[i][k];
      }
    }
    final divisor = augmented[i][i];
    for (var j = 2 * n - 1; j >= i; j--) {
      augmented[i][j] /= divisor;
    }
  }

  return [for (final row in augmented) row.sublist(n)];
}
