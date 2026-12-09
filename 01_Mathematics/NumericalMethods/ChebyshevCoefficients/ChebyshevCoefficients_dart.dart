import 'dart:math';

double testFunc(double x) {
  return cos(x);
}

double mapper(double x, double minX, double maxX, double minTo, double maxTo) {
  return (x - minX) / (maxX - minX) * (maxTo - minTo) + minTo;
}

List<double> chebCoef(
    double Function(double) func, int n, double min, double max) {
  List<double> coef = List<double>.filled(n, 0.0);
  for (int i = 0; i < n; i++) {
    double f = func(mapper(cos(pi * (i + 0.5) / n), -1, 1, min, max)) * 2 / n;
    for (int j = 0; j < n; j++) {
      coef[j] += f * cos(pi * j * (i + 0.5) / n);
    }
  }
  return coef;
}

double chebApprox(double x, int n, double min, double max, List<double> coef) {
  double a = 1;
  double b = mapper(x, min, max, -1, 1);
  double c = double.nan;
  double res = coef[0] / 2 + coef[1] * b;
  x = 2 * b;
  int i = 2;
  while (i < n) {
    c = x * b - a;
    res += coef[i] * c;
    a = b;
    b = c;
    i++;
  }
  return res;
}

void main() {
  int N = 10;
  double min = 0;
  double max = 1;
  List<double> c = chebCoef(testFunc, N, min, max);
  print("Coefficients:");
  for (int i = 0; i < N; i++) {
    print("\t${c[i]}");
  }
  print("\n\nApproximation:\n\t x \t func(x) \t approx \t diff");
  for (int i = 0; i < 20; i++) {
    double x = mapper(i.toDouble(), 0.0, 20.0, min, max);
    double f = testFunc(x);
    double approx = chebApprox(x, N, min, max, c);
    print(
        "\t${x.toStringAsFixed(3)} \t${f.toStringAsFixed(10)} \t${approx.toStringAsFixed(10)} \t${(approx - f).toStringAsExponential(2)}");
  }
}
