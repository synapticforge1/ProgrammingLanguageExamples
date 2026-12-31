// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
bool rotationEqual(List<int> a, List<int> b) {
  final n = a.length;
  for (var r = 0; r < n; r++) {
    var ok = true;
    for (var i = 0; i < n; i++) {
      if (a[(r + i) % n] != b[i]) {
        ok = false;
        break;
      }
    }
    if (ok) return true;
  }
  return false;
}

/// Checks if two perimeters are equal by rotation or reflection.
bool perimEqual(List<int> p1, List<int> p2) {
  if (p1.length != p2.length) return false;
  final set1 = p1.toSet();
  final set2 = p2.toSet();
  if (set1.length != set2.length || !set1.containsAll(set2)) return false;
  if (rotationEqual(p1, p2)) return true;
  return rotationEqual(p1, p2.reversed.toList());
}

List<List<int>> sortedEdges(List<List<int>> e) {
  final edges = [for (final x in e) [x[0], x[1]]];
  edges.sort((a, b) => a[0] != b[0] ? a[0] - b[0] : a[1] - b[1]);
  return edges;
}

/// Converts a collection of edges into an ordered perimeter sequence; null when the format is invalid.
List<int>? edgeToPeriphery(List<List<int>> e) {
  final edges = sortedEdges(e);
  if (edges.isEmpty) return [];
  final first = edges.removeAt(0);
  final p = <int>[first[0], first[1]];
  var last = first[1];
  while (edges.isNotEmpty) {
    var found = false;
    for (var n = 0; n < edges.length; n++) {
      final i = edges[n][0];
      final j = edges[n][1];
      if (i == last) {
        p.add(j);
        last = j;
        edges.removeAt(n);
        found = true;
        break;
      } else if (j == last) {
        p.add(i);
        last = i;
        edges.removeAt(n);
        found = true;
        break;
      }
    }
    if (!found) return null;
  }
  p.removeLast();
  return p;
}

void main() {
  print('Perimeter format equality checks:');
  final eqChecks = [
    ['Q', [8, 1, 3], 'R', [1, 3, 8]],
    ['U', [18, 8, 14, 10, 12, 17, 19], 'V', [8, 14, 10, 12, 17, 19, 18]],
  ];
  for (final c in eqChecks) {
    final eq = perimEqual(c[1] as List<int>, c[3] as List<int>) ? '==' : '!=';
    print('  ${c[0]} $eq ${c[2]}');
  }

  print('\nEdge to perimeter format translations:');
  final edgeD = <String, List<List<int>>>{
    'E': [[1, 11], [7, 11], [1, 7]],
    'F': [[11, 23], [1, 17], [17, 23], [1, 11]],
    'G': [[8, 14], [17, 19], [10, 12], [10, 14], [12, 17], [8, 18], [18, 19]],
    'H': [[1, 3], [9, 11], [3, 11], [1, 11]],
  };
  edgeD.forEach((name, edges) {
    final result = edgeToPeriphery(edges);
    final shown = sortedEdges(edges).map((x) => '(${x[0]}, ${x[1]})').join(', ');
    print('  $name: {$shown}\n     -> ${result == null ? '>>>Error! Invalid edge format<<<' : result.toString()}');
  });
}
