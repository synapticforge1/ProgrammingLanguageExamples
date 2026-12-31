// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
// state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y).
import 'dart:math';

class XY {
  final double x, y;
  int key = 0;
  XY(this.x, this.y);
}

double distance(XY p1, XY p2) {
  final dx = p2.x - p1.x, dy = p2.y - p1.y;
  return sqrt(dx * dx + dy * dy);
}

List<XY>? closestPair(List<XY> input) {
  if (input.length < 2) throw ArgumentError('2 points required');
  var s = List<XY>.from(input);
  const scale = 100.0;
  var dxi = 0.0;
  for (var j = 1;; j++) {
    final rp = j % s.length;
    final xi = s[rp];
    dxi = 2 * scale;
    for (var p = 0; p < s.length; p++) {
      if (p != rp) {
        final dq = distance(xi, s[p]);
        if (dq < dxi) dxi = dq;
      }
    }
    final invB = 3 / dxi;
    final mx = (scale * invB).toInt() + 1;
    final hm = <int, int>{};
    for (final p in s) {
      final key = (p.x * invB).toInt() * mx + (p.y * invB).toInt();
      p.key = key;
      hm[key] = (hm[key] ?? 0) + 1;
    }
    final s2 = <XY>[];
    final nx = [-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1];
    for (final p in s) {
      var nn = 0;
      for (final ofs in nx) {
        nn += hm[p.key + ofs] ?? 0;
        if (nn > 1) {
          s2.add(p);
          break;
        }
      }
    }
    if (s2.isEmpty) break;
    s = s2;
  }
  final invB2 = 1 / dxi;
  final mx2 = (scale * invB2).toInt() + 1;
  final hm2 = <int, List<int>>{};
  for (var i = 0; i < s.length; i++) {
    final p = s[i];
    final key = (p.x * invB2).toInt() * mx2 + (p.y * invB2).toInt();
    p.key = key;
    hm2.putIfAbsent(key, () => []).add(i);
  }
  var min = scale * 2;
  List<XY>? best;
  final nx2 = [-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1];
  for (var ip = 0; ip < s.length; ip++) {
    final p = s[ip];
    for (final ofs in nx2) {
      final cell = hm2[p.key + ofs];
      if (cell == null) continue;
      for (final iq in cell) {
        if (ip != iq) {
          final d1 = distance(p, s[iq]);
          if (d1 < min) {
            min = d1;
            best = [p, s[iq]];
          }
        }
      }
    }
  }
  return best;
}

int state = 1;

double coord() {
  state = state * 48271 % 2147483647;
  return (state % 100000000) / 1e6;
}

void main() {
  const n = 20000;
  final points = <XY>[];
  for (var i = 0; i < n; i++) {
    final x = coord();
    final y = coord();
    points.add(XY(x, y));
  }
  final r = closestPair(points);
  if (r != null) {
    print('Point 1: {X: ${r[0].x.toStringAsFixed(6)}, Y: ${r[0].y.toStringAsFixed(6)}}');
    print('Point 2: {X: ${r[1].x.toStringAsFixed(6)}, Y: ${r[1].y.toStringAsFixed(6)}}');
    print('Distance: ${distance(r[0], r[1]).toStringAsFixed(10)}');
  }
}
