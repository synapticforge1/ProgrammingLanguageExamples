// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data and output format (phi and the error rounded to 14 significant digits, written like Python's repr, D74). See ATTRIBUTION.md.
import 'dart:math';

// 14 significant digits (D74; the values here are never exact ties), in the form of Python's repr
String fmt(double x) {
  final parts = x.toStringAsExponential(13).split('e');
  final e = int.parse(parts[1]);
  var d = parts[0].replaceAll('.', '').replaceAll('-', '').replaceFirst(RegExp(r'0+$'), '');
  if (d.isEmpty) d = '0';
  final sign = x < 0 ? '-' : '';
  if (e < -4 || e >= 16) {
    final m = d.length > 1 ? '${d[0]}.${d.substring(1)}' : d;
    return '$sign${m}e${e < 0 ? '-' : '+'}${e.abs() < 10 ? '0' : ''}${e.abs()}';
  }
  if (e < 0) return '${sign}0.${'0' * (-e - 1)}$d';
  if (d.length <= e + 1) return '$sign$d${'0' * (e + 1 - d.length)}.0';
  return '$sign${d.substring(0, e + 1)}.${d.substring(e + 1)}';
}

void iterate() {
  int count = 0;
  double phi0 = 1.0;
  double phi1;
  double difference;
  do {
    phi1 = 1.0 + (1.0 / phi0);
    difference = (phi1 - phi0).abs();
    phi0 = phi1;
    count += 1;
  } while (1.0e-5 < difference);

  print("Final value of phi : ${fmt(phi1)}");
  print("Number of iterations : $count");
  print("Error (approx) : ${fmt(phi1 - (0.5 * (1.0 + sqrt(5.0))))}");
}

void main() {
  iterate();
}
