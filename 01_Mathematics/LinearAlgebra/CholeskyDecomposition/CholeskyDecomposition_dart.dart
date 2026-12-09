import 'dart:math';

void main() {
  List<List<double>> test1 = [
    [25, 15, -5],
    [15, 18, 0],
    [-5, 0, 11],
  ];
  List<List<double>> test2 = [
    [18, 22, 54, 42],
    [22, 70, 86, 62],
    [54, 86, 174, 134],
    [42, 62, 134, 106],
  ];
  List<List<double>> chol1 = cholesky(test1);
  List<List<double>> chol2 = cholesky(test2);
  print("Test 1: ");
  printMatrix(test1);
  print("");
  print("Lower Cholesky 1: ");
  printMatrix(chol1);
  print("");
  print("Test 2: ");
  printMatrix(test2);
  print("");
  print("Lower Cholesky 2: ");
  printMatrix(chol2);
}

void printMatrix(List<List<double>> a) {
  int n = a.length;
  for (int r = 0; r < n; r++) {
    String s = "";
    for (int c = 0; c < n; c++) {
      s += a[r][c].toStringAsFixed(5).padLeft(9) + ",";
    }
    print(s);
  }
}

List<List<double>> cholesky(List<List<double>> a) {
  int n = a.length;
  List<List<double>> ret = List.generate(n, (i) => List.filled(n, 0.0));
  for (int r = 0; r < n; r++) {
    for (int c = 0; c <= r; c++) {
      if (c == r) {
        double sum = 0;
        for (int j = 0; j < c; j++) {
          sum += ret[c][j] * ret[c][j];
        }
        ret[c][c] = sqrt(a[c][c] - sum);
      } else {
        double sum = 0;
        for (int j = 0; j < c; j++) {
          sum += ret[r][j] * ret[c][j];
        }
        ret[r][c] = 1.0 / ret[c][c] * (a[r][c] - sum);
      }
    }
  }
  return ret;
}
