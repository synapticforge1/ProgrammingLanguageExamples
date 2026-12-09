import 'dart:math' show Random, sqrt, pow;

class XY {
  double x;
  double y;
  int key;

  XY(this.x, this.y, [this.key = 0]);
}

double d(XY p1, XY p2) {
  return sqrt(pow(p2.x - p1.x, 2) + pow(p2.y - p1.y, 2));
}

List<XY>? closestPair(List<XY> s, double scale) {
  if (s.length < 2) {
    throw ArgumentError("2 points required");
  }
  double dxi = 2 * scale;
  for (int i = 1; i <= s.length; i++) {
    int rp = i % s.length;
    XY xi = s[rp];
    for (int p = 0; p < s.length; p++) {
      if (p != rp) {
        double dq = d(xi, s[p]);
        if (dq < dxi) {
          dxi = dq;
        }
      }
    }
    double invB = 3 / dxi;
    int mx = (scale * invB).toInt() + 1;
    Map<int, int> hm = {};
    for (int ip = 0; ip < s.length; ip++) {
      int key = (s[ip].x * invB).toInt() * mx + (s[ip].y * invB).toInt();
      s[ip].key = key;
      hm[key] = (hm[key] ?? 0) + 1;
    }
    List<XY> s2 = [];
    List<int> nx = [-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1];
    for (int i = 0; i < s.length; i++) {
      int nn = 0;
      for (int ofs in nx) {
        nn += hm[s[i].key + ofs] ?? 0;
        if (nn > 1) {
          s2.add(s[i]);
          break;
        }
      }
    }
    if (s2.isEmpty) {
      break;
    }
    s = s2;
  }
  double invB = 1 / dxi;
  int mx = (scale * invB).toInt() + 1;
  Map<int, List<int>> hm = {};
  for (int i = 0; i < s.length; i++) {
    int key = (s[i].x * invB).toInt() * mx + (s[i].y * invB).toInt();
    s[i].key = key;
    hm.putIfAbsent(key, () => []).add(i);
  }
  double minDist = scale * 2;
  XY? p1;
  XY? p2;
  List<int> nx = [-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1];
  for (int ip = 0; ip < s.length; ip++) {
    for (int ofs in nx) {
      for (int iq in hm[s[ip].key + ofs] ?? []) {
        if (ip != iq) {
          double d1 = d(s[ip], s[iq]);
          if (d1 < minDist) {
            minDist = d1;
            p1 = s[ip];
            p2 = s[iq];
          }
        }
      }
    }
  }
  return p1 != null && p2 != null ? [p1, p2] : null;
}

void main() {
  const int n = 1000000;
  const double scale = 100.0;
  Random random = Random();
  List<XY> points = List.generate(
      n, (_) => XY(random.nextDouble() * scale, random.nextDouble() * scale));
  List<XY>? result = closestPair(points, scale);
  if (result != null) {
    XY p1 = result[0];
    XY p2 = result[1];
    print('Point 1: {x: ${p1.x}, y: ${p1.y}, key: ${p1.key}}');
    print('Point 2: {x: ${p2.x}, y: ${p2.y}, key: ${p2.key}}');
    print('Distance: ${d(p1, p2)}');
  }
}
