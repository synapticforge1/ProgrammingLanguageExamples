void main() {
  int start = 1, end = 1000;
  double sum = 0.0;
  for (int i = start; i <= end; i++) {
    sum += invSqr(i.toDouble());
  }
  print(sum.toStringAsFixed(14));
}

double invSqr(double n) {
  return 1 / (n * n);
}
