// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Float output follows D74: the bounding box and each area estimate are rounded to 14 significant digits (fmt).

class Circle {
  final double x, y, r;
  const Circle(this.x, this.y, this.r);
}

// 14 significant digits (D74; the values here are never exact ties), shortest form: Dart prints 1.0 and 0.5 like Python
String fmt(double x) => double.parse(x.toStringAsPrecision(14)).toString();

// Van der Corput sequence, term n in the given base
double vdc(int n, int base) {
  double v = 0.0, denom = 1.0;
  while (n > 0) {
    denom *= base;
    final rem = n % base;
    n ~/= base;
    v += rem / denom;
  }
  return v;
}

List<double> boundingBox(List<Circle> cs) {
  double minx = double.infinity, maxx = double.negativeInfinity;
  double miny = double.infinity, maxy = double.negativeInfinity;
  for (final c in cs) {
    if (c.x - c.r < minx) minx = c.x - c.r;
    if (c.x + c.r > maxx) maxx = c.x + c.r;
    if (c.y - c.r < miny) miny = c.y - c.r;
    if (c.y + c.r > maxy) maxy = c.y + c.r;
  }
  return [minx, maxx, miny, maxy];
}

bool circleIsInCircle(Circle c1, Circle c2) {
  final dx = c2.x - c1.x;
  final dy = c2.y - c1.y;
  return dx * dx + dy * dy <= (c1.r - c2.r) * (c1.r - c2.r);
}

void removeCoveredCircles(List<Circle> cs) {
  for (var i = 0; i < cs.length; i++) {
    for (var j = cs.length - 1; j > i; j--) {
      if (circleIsInCircle(cs[i], cs[j])) cs.removeAt(j);
    }
  }
}

void main() {
  final circles = <Circle>[
    Circle(1.6417233788, 1.6121789534, 0.0848270516),
    Circle(-1.4944608174, 1.2077959613, 1.1039549836),
    Circle(0.6110294452, -0.6907087527, 0.9089162485),
    Circle(0.3844862411, 0.2923344616, 0.2375743054),
    Circle(-0.2495892950, -0.3832854473, 1.0845181219),
    Circle(1.7813504266, 1.6178237031, 0.8162655711),
    Circle(-0.1985249206, -0.8343333301, 0.0538864941),
    Circle(-1.7011985145, -0.1263820964, 0.4776976918),
    Circle(-0.4319462812, 1.4104420482, 0.7886291537),
    Circle(0.2178372997, -0.9499557344, 0.0357871187),
    Circle(-0.6294854565, -1.3078893852, 0.7653357688),
    Circle(1.7952608455, 0.6281269104, 0.2727652452),
    Circle(1.4168575317, 1.0683357171, 1.1016025378),
    Circle(1.4637371396, 0.9463877418, 1.1846214562),
    Circle(-0.5263668798, 1.7315156631, 1.4428514068),
    Circle(-1.2197352481, 0.9144146579, 1.0727263474),
    Circle(-0.1389358881, 0.1092805780, 0.7350208828),
    Circle(1.5293954595, 0.0030278255, 1.2472867347),
    Circle(-0.5258728625, 1.3782633069, 1.3495508831),
    Circle(-0.1403562064, 0.2437382535, 1.3804956588),
    Circle(0.8055826339, -0.0482092025, 0.3327165165),
    Circle(-0.6311979224, 0.7184578971, 0.2491045282),
    Circle(1.4685857879, -0.8347049536, 1.3670667538),
    Circle(-0.6855727502, 1.6465021616, 1.0593087096),
    Circle(0.0152957411, 0.0638919221, 0.9771215985)
  ];
  circles.sort((a, b) => b.r.compareTo(a.r));

  print('Originally ${circles.length} circles');
  var bb = boundingBox(circles);
  print('Bounding box: (${fmt(bb[0])}, ${fmt(bb[1])}, ${fmt(bb[2])}, ${fmt(bb[3])})');
  removeCoveredCircles(circles);
  print('  down to ${circles.length}  due to some being wholly covered by others');

  bb = boundingBox(circles);
  final minx = bb[0], maxx = bb[1], miny = bb[2], maxy = bb[3];
  final circles2 = [for (final c in circles) Circle(c.x - minx, c.y - miny, c.r * c.r)];
  final scalex = maxx - minx, scaley = maxy - miny;
  var pcount = 0, inside = 0;
  var last = '';

  while (true) {
    pcount++;
    final px = vdc(pcount - 1, 2) * scalex;
    final py = vdc(pcount - 1, 3) * scaley;
    for (final c in circles2) {
      final dx = px - c.x;
      final dy = py - c.y;
      if (dx * dx + dy * dy <= c.r) {
        inside++;
        break;
      }
    }
    if (pcount % 100000 == 0) {
      final area = (inside / pcount) * scalex * scaley;
      print('Points: ${pcount.toString().padLeft(8)}, Area estimate: ${fmt(area)}');
      final cur = area.toStringAsFixed(4);
      if (cur == last) break;
      last = cur;
    }
  }

  print('The value has settled to $last');
}
