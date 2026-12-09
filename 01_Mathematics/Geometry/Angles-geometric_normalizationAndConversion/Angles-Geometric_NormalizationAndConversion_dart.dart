import 'dart:math';

void main() => printAngles(
    -2.0, -1.0, 0.0, 1.0, 2.0, 6.2831853, 16, 57.2957795, 359, 6399, 1000000);

void printAngles(List<double> angles) {
  List<String> names = ["Degrees", "Gradians", "Mils", "Radians"];
  double rnd(double a) => (a * 10000).round() / 10000;
  List<double Function(double)> normal = [
    normalizeDeg,
    normalizeGrad,
    normalizeMil,
    normalizeRad
  ];
  List<List<double Function(double)>> convert = [
    [identity, degToGrad, degToMil, degToRad],
    [gradToDeg, identity, gradToMil, gradToRad],
    [milToDeg, milToGrad, identity, milToRad],
    [radToDeg, radToGrad, radToMil, identity]
  ];

  print("${"Angle".padLeft(16)}${"Normalized".padLeft(16)}${"Unit".padLeft(16)}"
      "${"Degrees".padLeft(16)}${"Gradians".padLeft(16)}${"Mils".padLeft(16)}${"Radians".padLeft(16)}");
  for (double angle in angles) {
    for (int i = 0; i < 4; i++) {
      double nAngle = normal[i](angle);
      print(
          "${rnd(angle).toString().padLeft(16)}${rnd(nAngle).toString().padLeft(16)}"
          "${names[i].padLeft(16)}${rnd(convert[i][0](nAngle)).toString().padLeft(16)}"
          "${rnd(convert[i][1](nAngle)).toString().padLeft(16)}${rnd(convert[i][2](nAngle)).toString().padLeft(16)}"
          "${rnd(convert[i][3](nAngle)).toString().padLeft(16)}");
    }
  }
}

double identity(double angle) => angle;
double normalizeDeg(double angle) => normalize(angle, 360);
double normalizeGrad(double angle) => normalize(angle, 400);
double normalizeMil(double angle) => normalize(angle, 6400);
double normalizeRad(double angle) => normalize(angle, 2 * pi);
double normalize(double angle, double n) {
  while (angle <= -n) angle += n;
  while (angle >= n) angle -= n;
  return angle;
}

double degToGrad(double angle) => angle * 10 / 9;
double degToMil(double angle) => angle * 160 / 9;
double degToRad(double angle) => angle * pi / 180;
double gradToDeg(double angle) => angle * 9 / 10;
double gradToMil(double angle) => angle * 16;
double gradToRad(double angle) => angle * pi / 200;
double milToDeg(double angle) => angle * 9 / 160;
double milToGrad(double angle) => angle / 16;
double milToRad(double angle) => angle * pi / 3200;
double radToDeg(double angle) => angle * 180 / pi;
double radToGrad(double angle) => angle * 200 / pi;
double radToMil(double angle) => angle * 3200 / pi;
