// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.

// 14 significant digits (D74; the values here are never exact ties), shortest form: Dart prints 1.0 and 0.5 like Python; zero prints as 0.0
String fmt(double x) => x == 0 ? '0.0' : double.parse(x.toStringAsPrecision(14)).toString();

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
(List<List<double>>, List<List<int>>) subdivide(List<List<double>> pts, List<List<int>> faces) {
  final np = pts.length, nf = faces.length;

  // face point: average of the face's points
  final fp = List.generate(nf, (_) => [0.0, 0.0, 0.0]);
  for (var f = 0; f < nf; f++) {
    for (var j = 0; j < 3; j++) {
      var s = 0.0;
      for (var k = 0; k < 4; k++) {
        s += pts[faces[f][k]][j];
      }
      fp[f][j] = s / 4;
    }
  }

  // edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
  final keys = <int>[];
  for (var f = 0; f < nf; f++) {
    for (var k = 0; k < 4; k++) {
      final a = faces[f][k], b = faces[f][(k + 1) % 4];
      keys.add(((a < b ? a : b) * 1000 + (a < b ? b : a)) * 1000 + f);
    }
  }
  keys.sort();
  final elo = <int>[], ehi = <int>[], ef1 = <int>[], ef2 = <int>[];
  final ec = <List<double>>[], ep = <List<double>>[];
  for (var i = 0; i < keys.length;) {
    elo.add(keys[i] ~/ 1000000);
    ehi.add(keys[i] ~/ 1000 % 1000);
    ef1.add(keys[i] % 1000);
    if (i + 1 < keys.length && keys[i + 1] ~/ 1000 == keys[i] ~/ 1000) {
      ef2.add(keys[i + 1] % 1000);
      i += 2;
    } else {
      ef2.add(-1);
      i += 1;
    }
    final e = elo.length - 1;
    final f2 = ef2[e] < 0 ? ef1[e] : ef2[e];
    final c = [0.0, 0.0, 0.0], p = [0.0, 0.0, 0.0];
    for (var j = 0; j < 3; j++) {
      final s = pts[elo[e]][j] + pts[ehi[e]][j];
      c[j] = s / 2;
      final t = fp[ef1[e]][j] + fp[f2][j];
      final cfp = t / 2;
      final u = c[j] + cfp;
      p[j] = u / 2;
    }
    ec.add(c);
    ep.add(p);
  }
  final ne = elo.length;

  // sums of the face points and of the edge centers around each point
  final tf = List.generate(np, (_) => [0.0, 0.0, 0.0]);
  final te = List.generate(np, (_) => [0.0, 0.0, 0.0]);
  final cf = List.filled(np, 0), ce = List.filled(np, 0);
  for (var f = 0; f < nf; f++) {
    for (var k = 0; k < 4; k++) {
      final v = faces[f][k];
      for (var j = 0; j < 3; j++) {
        tf[v][j] = tf[v][j] + fp[f][j];
      }
      cf[v]++;
    }
  }
  for (var e = 0; e < ne; e++) {
    for (final v in [elo[e], ehi[e]]) {
      for (var j = 0; j < 3; j++) {
        te[v][j] = te[v][j] + ec[e][j];
      }
      ce[v]++;
    }
  }

  // new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
  final newP = <List<double>>[];
  for (var v = 0; v < np; v++) {
    final n = cf[v].toDouble();
    final m1 = (n - 3.0) / n, m2 = 1.0 / n, m3 = 2.0 / n;
    final q = [0.0, 0.0, 0.0];
    for (var j = 0; j < 3; j++) {
      final afp = tf[v][j] / cf[v];
      final ame = te[v][j] / ce[v];
      final p1 = pts[v][j] * m1;
      final p2 = afp * m2;
      final p3 = ame * m3;
      final p4 = p1 + p2;
      q[j] = p4 + p3;
    }
    newP.add(q);
  }
  newP.addAll(fp);
  newP.addAll(ep);

  // each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
  final newF = <List<int>>[];
  for (var f = 0; f < nf; f++) {
    final q = [0, 0, 0, 0], ed = [-1, -1, -1, -1];
    for (var k = 0; k < 4; k++) {
      final a = faces[f][k], b = faces[f][(k + 1) % 4];
      final lo = a < b ? a : b, hi = a < b ? b : a;
      q[k] = a;
      for (var e = 0; e < ne; e++) {
        if (elo[e] == lo && ehi[e] == hi) {
          ed[k] = np + nf + e;
          break;
        }
      }
    }
    for (var k = 0; k < 4; k++) {
      newF.add([q[k], ed[k], np + f, ed[(k + 3) % 4]]);
    }
  }
  return (newP, newF);
}

void main() {
  var points = <List<double>>[
    [-1.0, 1.0, 1.0], [-1.0, -1.0, 1.0], [1.0, -1.0, 1.0], [1.0, 1.0, 1.0],
    [1.0, -1.0, -1.0], [1.0, 1.0, -1.0], [-1.0, -1.0, -1.0], [-1.0, 1.0, -1.0],
  ];
  var faces = <List<int>>[
    [0, 1, 2, 3], [3, 2, 4, 5], [5, 4, 6, 7], [7, 0, 3, 5], [7, 6, 1, 0], [6, 1, 2, 4],
  ];
  final out = StringBuffer();
  out.write('Catmull-Clark subdivision of a cube, 2 iterations\n');
  for (var i = 0; i < 2; i++) {
    (points, faces) = subdivide(points, faces);
    out.write('iteration ${i + 1}: ${points.length} points, ${faces.length} faces\n');
  }
  out.write('points\n');
  for (var i = 0; i < points.length; i++) {
    out.write('$i ${fmt(points[i][0])} ${fmt(points[i][1])} ${fmt(points[i][2])}\n');
  }
  out.write('faces\n');
  for (var i = 0; i < faces.length; i++) {
    out.write('$i ${faces[i][0]} ${faces[i][1]} ${faces[i][2]} ${faces[i][3]}\n');
  }
  print(out.toString().trimRight());
}
