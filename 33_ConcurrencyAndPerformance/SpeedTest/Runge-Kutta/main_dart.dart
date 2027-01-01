// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const end = 10.0;

double slope(double t, double y) => t * sqrt(y);

// The textbook form: works for any slope function and keeps every point.
double general(double Function(double, double) f, int steps) {
  final h = end / steps;
  final ys = Float64List(steps + 1);
  ys[0] = 1;
  for (var i = 0; i < steps; i++) {
    final t = i * h, y = ys[i];
    final k1 = h * f(t, y);
    final k2 = h * f(t + h / 2, y + k1 / 2);
    final k3 = h * f(t + h / 2, y + k2 / 2);
    final k4 = h * f(t + h, y + k3);
    ys[i + 1] = y + (k1 + 2 * k2 + 2 * k3 + k4) / 6;
  }
  return ys[steps];
}

// The same method with the slope written into the loop, and only the last point kept.
double writtenOut(double y, int steps) {
  final h = end / steps, half = h / 2, sixth = h / 6;
  for (var i = 0; i < steps; i++) {
    final t = i * h, mid = t + half;
    final a = t * sqrt(y);
    final b = mid * sqrt(y + half * a);
    final c = mid * sqrt(y + half * b);
    final d = (t + h) * sqrt(y + h * c);
    y += sixth * (a + 2 * (b + c) + d);
  }
  return y;
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
double extrapolation(double Function(double, double) f, int steps) {
  final h = end / steps;
  final table = Float64List(7);
  var y = 1.0;
  for (var i = 0; i < steps; i++) {
    final t = i * h, first = f(t, y);
    for (var k = 0; k < table.length; k++) {
      final parts = 2 * (k + 1);
      final part = h / parts;
      var before = y, now = y + part * first;
      for (var s = 1; s < parts; s++) {
        (before, now) = (now, before + 2 * part * f(t + s * part, now));
      }
      table[k] = (before + now + part * f(t + h, now)) / 2;
      for (var j = k - 1; j >= 0; j--) {
        final ratio = parts / (2 * (j + 1));
        table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1);
      }
    }
    y = table[0];
  }
  return y;
}

// Finishes one start value before it begins the next.
void oneByOne(Float64List ys, int steps) {
  for (var i = 0; i < ys.length; i++) {
    ys[i] = writtenOut(ys[i], steps);
  }
}

// Takes every start value one step further, then does the next step. The values do not depend on each other, so the
// processor works on several at once. Dart's vector type Float64x2 was no faster here.
void sideBySide(Float64List ys, int steps) {
  final h = end / steps;
  final half = h / 2, sixth = h / 6;
  for (var step = 0; step < steps; step++) {
    final t = step * h, mid = t + half, last = t + h;
    for (var i = 0; i < ys.length; i++) {
      final y = ys[i];
      final a = t * sqrt(y);
      final b = mid * sqrt(y + half * a);
      final c = mid * sqrt(y + half * b);
      final d = last * sqrt(y + h * c);
      ys[i] = y + sixth * (a + 2 * (b + c) + d);
    }
  }
}

void reportOne(String name, int steps, double Function(int) solve) {
  final watch = Stopwatch()..start();
  final y = solve(steps);
  final ms = watch.elapsedMicroseconds / 1000;
  // Neighbouring doubles near 676 are 2^-43 apart, so this is a whole number.
  final units = ((y - 676) * (1 << 43)).toInt();
  print('One start value, $name, $steps steps: y(10) = ${y.toStringAsFixed(6)}, off by $units units in the last place');
  stderr.writeln('One start value, $name, $steps steps: ${ms.toStringAsFixed(3)} ms');
}

void reportMany(String name, int steps, void Function(Float64List, int) solve) {
  final ys = Float64List.fromList([for (var i = 0; i < 1000; i++) 1 + i / 100]);
  final watch = Stopwatch()..start();
  solve(ys, steps);
  final ms = watch.elapsedMicroseconds / 1000;
  final total = ys.reduce((sum, y) => sum + y);
  print('${ys.length} start values, $name, $steps steps: sum of y(10) = ${total.toStringAsFixed(6)}');
  stderr.writeln('${ys.length} start values, $name, $steps steps: ${ms.toStringAsFixed(3)} ms');
}

void main() {
  reportOne('general', 1000000, (steps) => general(slope, steps));
  reportOne('written out', 1000000, (steps) => writtenOut(1, steps));
  reportOne('extrapolation', 10, (steps) => extrapolation(slope, steps));
  reportMany('one by one', 1000, oneByOne);
  reportMany('side by side', 1000, sideBySide);
}
