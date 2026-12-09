import 'dart:math' as math;

void main() {
  double e0 = 0;
  double e = 2;
  int n = 0;
  double fact = 1;
  while ((e - e0) > 1e-15) {
    e0 = e;
    n += 1;
    fact *= 2 * n * (2 * n + 1);
    e += (2.0 * n + 2) / fact;
  }
  print("Computed e = $e");
  print("Real e = ${math.e}");
  print("Error = ${math.e - e}");
  print("Number of iterations = $n");
}
