// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
import 'dart:io';

typedef MathFunction = double Function(double x);
typedef IntegrationMethod = double Function(MathFunction f, double x, double h);

double leftRect(MathFunction f, double x, double h) => f(x);
double midRect(MathFunction f, double x, double h) => f(x + h / 2);
double rightRect(MathFunction f, double x, double h) => f(x + h);
double trapezium(MathFunction f, double x, double h) => (f(x) + f(x + h)) / 2;
double simpson(MathFunction f, double x, double h) => (f(x) + 4 * f(x + h / 2) + f(x + h)) / 6;

double cube(double x) => x * x * x;
double reciprocal(double x) => 1 / x;
double identity(double x) => x;

double integrate(MathFunction f, double a, double b, int steps, IntegrationMethod meth) {
  final h = (b - a) / steps;
  var sum = 0.0;
  for (var i = 0; i < steps; i++) {
    sum += meth(f, a + i * h, h);
  }
  return h * sum;
}

class TestCase {
  final double a, b;
  final int steps;
  final MathFunction func;
  final String funcName;
  const TestCase(this.a, this.b, this.steps, this.func, this.funcName);
}

void main() {
  const testCases = [
    TestCase(0, 1, 100, cube, 'cube'),
    TestCase(1, 100, 1000, reciprocal, 'reciprocal'),
    TestCase(0, 5000, 5000000, identity, 'identity'),
    TestCase(0, 6000, 6000000, identity, 'identity'),
  ];
  const rules = <String, IntegrationMethod>{
    'leftRect': leftRect,
    'midRect': midRect,
    'rightRect': rightRect,
    'trapezium': trapezium,
    'simpson': simpson,
  };
  for (final t in testCases) {
    for (final note in ['steps', 'steps and fractions']) {
      for (final rule in rules.entries) {
        final result = integrate(t.func, t.a, t.b, t.steps, rule.value);
        stdout.write('${t.funcName} integrated using ${rule.key}\n');
        stdout.write('  from ${t.a.toStringAsFixed(1)} to ${t.b.toStringAsFixed(1)} (${t.steps} $note) = ${result.toStringAsFixed(7)}\n');
      }
    }
  }
}
