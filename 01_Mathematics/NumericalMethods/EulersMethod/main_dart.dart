// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints the one table that main_py.py prints (step 10, one line per step); the steps 2 and 5 and the analytic solution are left out.
const double k = 0.07;
const double initialTemp = 100.0;
const double finalTemp = 20.0;
const int startTime = 0;
const int endTime = 100;

void ivpEuler(double Function(double, double) function, double initialValue, int step) {
  var y = initialValue;
  for (int t = startTime; t <= endTime; t += step) {
    print('${t.toStringAsFixed(3).padLeft(6)} ${y.toStringAsFixed(3).padLeft(6)}');
    y += step * function(t.toDouble(), y);
  }
}

double cooling(double t, double temp) {
  return -k * (temp - finalTemp);
}

void main() {
  ivpEuler(cooling, initialTemp, 10);
}
