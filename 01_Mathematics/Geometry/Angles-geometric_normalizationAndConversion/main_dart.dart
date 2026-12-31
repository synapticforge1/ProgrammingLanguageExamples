// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math' as math;

double normalize(double angle, double n) {
  while (angle <= -n) {
    angle += n;
  }
  while (angle >= n) {
    angle -= n;
  }
  return angle;
}

double normalizeDeg(double angle) => normalize(angle, 360);
double normalizeGrad(double angle) => normalize(angle, 400);
double normalizeMil(double angle) => normalize(angle, 6400);
double normalizeRad(double angle) => normalize(angle, 2 * math.pi);
double degToGrad(double angle) => angle * 10 / 9;
double degToMil(double angle) => angle * 160 / 9;
double degToRad(double angle) => angle * math.pi / 180;
double gradToDeg(double angle) => angle * 9 / 10;
double gradToMil(double angle) => angle * 16;
double gradToRad(double angle) => angle * math.pi / 200;
double milToDeg(double angle) => angle * 9 / 160;
double milToGrad(double angle) => angle / 16;
double milToRad(double angle) => angle * math.pi / 3200;
double radToDeg(double angle) => angle * 180 / math.pi;
double radToGrad(double angle) => angle * 200 / math.pi;
double radToMil(double angle) => angle * 3200 / math.pi;
double identity(double angle) => angle;

// Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
// double, its exact error e comes from Dekker's two-product (no fma needed).
String fmt(double x) {
  final a = x.abs();
  final p = a * 10000.0;
  final c = 134217729.0 * a;
  final ah = c - (c - a);
  final al = a - ah;
  final e = (ah * 10000.0 - p) + al * 10000.0;
  final r = p.floorToDouble();
  final t = (p - r) - 0.5;
  var n = r.toInt();
  if (t > 0 || (t == 0 && e > 0)) {
    n++;
  } else if (t == 0 && e == 0 && n % 2 == 1) {
    n++;
  }
  var frac = (10000 + n % 10000).toString().substring(1).replaceAll(RegExp(r'0+$'), '');
  if (frac.isEmpty) frac = '0';
  return '${x < 0 ? '-' : ''}${n ~/ 10000}.$frac';
}

void printAngles(List<double> angles) {
  final names = ['Degrees', 'Gradians', 'Mils', 'Radians'];
  final normal = [normalizeDeg, normalizeGrad, normalizeMil, normalizeRad];
  final convert = [
    [identity, degToGrad, degToMil, degToRad],
    [gradToDeg, identity, gradToMil, gradToRad],
    [milToDeg, milToGrad, identity, milToRad],
    [radToDeg, radToGrad, radToMil, identity],
  ];
  print('Angle'.padRight(16) + 'Normalized'.padRight(16) + 'Unit'.padRight(16) + 'Degrees'.padRight(16) +
      'Gradians'.padRight(16) + 'Mils'.padRight(16) + 'Radians');
  for (final angle in angles) {
    for (var i = 0; i < 4; i++) {
      final nAngle = normal[i](angle);
      print(fmt(angle).padRight(16) + fmt(nAngle).padRight(16) + names[i].padRight(16) +
          fmt(convert[i][0](nAngle)).padRight(16) + fmt(convert[i][1](nAngle)).padRight(16) +
          fmt(convert[i][2](nAngle)).padRight(16) + fmt(convert[i][3](nAngle)));
    }
  }
}

void main() {
  printAngles([-2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1000000]);
}
