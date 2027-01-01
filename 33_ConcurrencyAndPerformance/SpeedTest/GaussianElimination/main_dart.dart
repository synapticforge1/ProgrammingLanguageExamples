// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

// n rows of n + 1 whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
List<Float64List> equations(int n) {
  var seed = 1;
  return List.generate(n, (_) {
    final row = Float64List(n + 1);
    var total = 0;
    for (var j = 0; j < n; j++) {
      seed = seed * 48271 % 2147483647;
      final number = seed % 2001 - 1000;
      row[j] = number.toDouble();
      total += number * (j % 10 + 1);
    }
    row[n] = total.toDouble();
    return row;
  });
}

// Swaps the row with the largest number in column k with row k. This keeps rounding errors small.
void pivot(List<Float64List> rows, int k) {
  var best = k;
  for (var i = k + 1; i < rows.length; i++) {
    if (rows[i][k].abs() > rows[best][k].abs()) best = i;
  }
  final row = rows[k];
  rows[k] = rows[best];
  rows[best] = row;
}

// Finds the answers from the last one to the first.
Float64List answers(List<Float64List> rows) {
  final n = rows.length;
  final x = Float64List(n);
  for (var i = n - 1; i >= 0; i--) {
    final row = rows[i];
    var rest = row[n];
    for (var j = i + 1; j < n; j++) {
      rest -= row[j] * x[j];
    }
    x[i] = rest / row[i];
  }
  return x;
}

// row -= factor * top, for the columns from..to-1
void subtract(Float64List row, Float64List top, double factor, int from, int to) {
  for (var j = from; j < to; j++) {
    row[j] -= factor * top[j];
  }
}

// Clears one column at a time.
void rowByRow(List<Float64List> rows) {
  final n = rows.length;
  for (var k = 0; k < n; k++) {
    pivot(rows, k);
    final top = rows[k];
    for (var i = k + 1; i < n; i++) {
      final row = rows[i];
      subtract(row, top, row[k] / top[k], k + 1, n + 1);
    }
  }
}

// Takes eight rows from one, each times its factor, which stands in the columns from `first` on.
void subtractEight(Float64List row, List<Float64List> rows, int first, int from) {
  final t0 = rows[first], t1 = rows[first + 1], t2 = rows[first + 2], t3 = rows[first + 3];
  final t4 = rows[first + 4], t5 = rows[first + 5], t6 = rows[first + 6], t7 = rows[first + 7];
  final f0 = row[first], f1 = row[first + 1], f2 = row[first + 2], f3 = row[first + 3];
  final f4 = row[first + 4], f5 = row[first + 5], f6 = row[first + 6], f7 = row[first + 7];
  for (var j = from; j < row.length; j++) {
    row[j] = row[j] - f0 * t0[j] - f1 * t1[j] - f2 * t2[j] - f3 * t3[j] //
        - f4 * t4[j] - f5 * t5[j] - f6 * t6[j] - f7 * t7[j];
  }
}

// Clears eight columns at a time.
void eightColumns(List<Float64List> rows) {
  final n = rows.length;
  for (var first = 0; first < n; first += 8) {
    final last = min(first + 8, n);
    // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
    for (var k = first; k < last; k++) {
      pivot(rows, k);
      final top = rows[k];
      for (var i = k + 1; i < n; i++) {
        final row = rows[i];
        row[k] /= top[k];
        subtract(row, top, row[k], k + 1, last);
      }
    }
    // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
    for (var i = first + 1; i < last; i++) {
      for (var k = first; k < i; k++) {
        subtract(rows[i], rows[k], rows[i][k], last, n + 1);
      }
    }
    for (var i = last; i < n; i++) {
      subtractEight(rows[i], rows, first, last);
    }
  }
}

void report(String name, int n, void Function(List<Float64List>) eliminate) {
  final rows = equations(n);
  final watch = Stopwatch()..start();
  eliminate(rows);
  final x = answers(rows);
  final ms = watch.elapsedMicroseconds / 1000;
  var total = 0.0, worst = 0.0;
  for (var i = 0; i < n; i++) {
    total += x[i];
    worst = max(worst, (x[i] - (i % 10 + 1)).abs());
  }
  final verdict = worst < 1e-9 ? 'below' : 'NOT below';
  print('$name, $n equations: sum of the answers = ${total.toStringAsFixed(6)}, largest error $verdict 0.000000001');
  stderr.writeln('$name, $n equations: ${ms.toStringAsFixed(3)} ms');
}

void main() {
  report('Row by row', 500, rowByRow);
  report('Fastest form', 500, eightColumns);
}
