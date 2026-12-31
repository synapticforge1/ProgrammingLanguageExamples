// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
import 'dart:io';

const int W = 60, H = 60, N = 12;
int state = 1;

int nextValue(int limit) {
  state = state * 48271 % 2147483647;
  return state % limit;
}

void main() {
  final nx = <int>[], ny = <int>[], nr = <int>[], ng = <int>[], nb = <int>[];
  for (var i = 0; i < N; i++) {
    nx.add(nextValue(W));
    ny.add(nextValue(H));
    nr.add(nextValue(256));
    ng.add(nextValue(256));
    nb.add(nextValue(256));
  }
  final sb = StringBuffer('P3\n$W $H\n255\n');
  for (var y = 0; y < H; y++) {
    for (var x = 0; x < W; x++) {
      var dmin = (nx[0] - x) * (nx[0] - x) + (ny[0] - y) * (ny[0] - y);
      var j = 0;
      for (var i = 1; i < N; i++) {
        final d = (nx[i] - x) * (nx[i] - x) + (ny[i] - y) * (ny[i] - y);
        if (d < dmin) {
          dmin = d;
          j = i;
        }
      }
      if (x > 0) sb.write(' ');
      sb.write('${nr[j]} ${ng[j]} ${nb[j]}');
    }
    sb.write('\n');
  }
  File('voronoi.ppm').writeAsStringSync(sb.toString());
  print('Wrote voronoi.ppm with $N sites');
}
