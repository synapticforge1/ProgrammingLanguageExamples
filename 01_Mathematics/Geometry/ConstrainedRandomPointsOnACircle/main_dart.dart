// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
import 'dart:io';

void main() {
  final points = <List<int>>[];
  for (var y = -15; y <= 15; y++) {
    for (var x = -15; x <= 15; x++) {
      final r2 = x * x + y * y;
      if (r2 >= 100 && r2 <= 225) points.add([x, y]);
    }
  }

  final grid = List.generate(31, (_) => List.filled(31, 0));
  var state = 1;
  for (var i = 0; i < 100; i++) {
    state = state * 48271 % 2147483647;
    final p = points[state % points.length];
    grid[p[1] + 15][p[0] + 15] = 1;
  }

  final sb = StringBuffer('P3\n31 31\n255\n');
  var count = 0;
  for (final row in grid) {
    sb.write(row.map((v) => v == 1 ? '255 0 255' : '0 0 0').join(' '));
    sb.write('\n');
    count += row.fold(0, (a, b) => a + b);
  }
  File('circle.ppm').writeAsStringSync(sb.toString());
  print('Wrote circle.ppm with $count distinct points');
}
