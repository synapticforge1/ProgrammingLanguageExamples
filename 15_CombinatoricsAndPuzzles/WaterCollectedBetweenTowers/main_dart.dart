// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math';

int waterCollected(List<int> tower) {
  final n = tower.length;
  final highestLeft = List<int>.filled(n, 0);
  final highestRight = List<int>.filled(n, 0);
  for (var i = 1; i < n; i++) {
    highestLeft[i] = max(highestLeft[i - 1], tower[i - 1]);
  }
  for (var i = n - 2; i >= 0; i--) {
    highestRight[i] = max(highestRight[i + 1], tower[i + 1]);
  }
  final waterLevel = [
    for (var i = 0; i < n; i++) max(min(highestLeft[i], highestRight[i]) - tower[i], 0)
  ];
  final total = waterLevel.fold<int>(0, (a, b) => a + b);
  print('highest_left:   $highestLeft');
  print('highest_right:  $highestRight');
  print('water_level:    $waterLevel');
  print('tower_level:    $tower');
  print('total_water:    $total');
  print('');
  return total;
}

void main() {
  final towers = [
    [1, 5, 3, 7, 2],
    [5, 3, 7, 2, 6, 4, 5, 9, 1, 2],
    [2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1],
    [5, 5, 5, 5],
    [5, 6, 7, 8],
    [8, 7, 7, 6],
    [6, 7, 10, 7, 6],
  ];
  for (final t in towers) {
    waterCollected(t);
  }
}
