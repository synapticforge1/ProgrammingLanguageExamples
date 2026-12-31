// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each.
import 'dart:io';
import 'dart:math';

int state = 1;

int nextState() => state = state * 48271 % 2147483647;

double randFloat() => nextState() / 2147483647;

int randInt(int n) => nextState() % n;

double gauss(double mean, int stdv) {
  var total = 0;
  for (var i = 0; i < 12; i++) {
    total += nextState();
  }
  return mean + stdv * (total / 2147483647 - 6);
}

double toGrid(double v) => (v * 16 + 0.5).floorToDouble() / 16;

class R2 {
  double x, y;
  R2(this.x, this.y);
}

class R2C extends R2 {
  int c; // cluster number
  R2C(super.x, super.y, this.c);
}

double hypot(double x, double y) => sqrt(x * x + y * y);

/// The index of the nearest mean to a given point, and the distance to it.
(int, double) nearest(R2 p, List<R2> mean) {
  var iMin = 0;
  var dMin = hypot(p.x - mean[0].x, p.y - mean[0].y);
  for (var i = 1; i < mean.length; i++) {
    final d = hypot(p.x - mean[i].x, p.y - mean[i].y);
    if (d < dMin) {
      dMin = d;
      iMin = i;
    }
  }
  return (iMin, dMin);
}

/// The ++ part: generates the initial means for the k-means algorithm.
List<R2> kmppSeeds(int k, List<R2C> data) {
  final s = <R2>[data[randInt(data.length)]];
  final d2 = List.filled(data.length, 0.0);
  while (s.length < k) {
    var sum = 0.0;
    for (final (j, p) in data.indexed) {
      final (_, dMin) = nearest(p, s);
      d2[j] = dMin * dMin;
      sum += d2[j];
    }
    final target = randFloat() * sum;
    var j = 0;
    for (sum = d2[0]; sum < target; sum += d2[j]) {
      j++;
    }
    s.add(data[j]);
  }
  return s;
}

/// The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0.
(List<R2>, List<int>) centroids(int k, List<R2C> data) {
  final mean = List.generate(k, (_) => R2(0, 0));
  final len = List.filled(k, 0);
  for (final p in data) {
    mean[p.c].x += p.x;
    mean[p.c].y += p.y;
    len[p.c]++;
  }
  for (var i = 0; i < k; i++) {
    if (len[i] == 0) continue;
    mean[i].x /= len[i];
    mean[i].y /= len[i];
  }
  return (mean, len);
}

/// Lloyd's algorithm
void kMeans(List<R2C> data, List<R2> seeds) {
  for (final p in data) {
    p.c = nearest(p, seeds).$1;
  }
  int changes;
  do {
    final (mean, _) = centroids(seeds.length, data);
    changes = 0;
    for (final p in data) {
      final (cMin, _) = nearest(p, mean);
      if (cMin != p.c) {
        changes++;
        p.c = cMin;
      }
    }
  } while (changes > 0);
}

void kmpp(int k, List<R2C> data) => kMeans(data, kmppSeeds(k, data));

class ECParam {
  final int k, nPoints, xBox, yBox, stdv;
  const ECParam(this.k, this.nPoints, this.xBox, this.yBox, this.stdv);
}

/// k origin points are picked in a box; the data are normally distributed around them.
(List<R2>, List<R2C>) genECData(ECParam ec) {
  final orig = <R2>[];
  final data = <R2C>[];
  for (var i = 0; i < ec.k; i++) {
    final x = randFloat() * ec.xBox;
    final y = randFloat() * ec.yBox;
    orig.add(R2(x, y));
    for (var j = 0; j < ec.nPoints ~/ ec.k; j++) {
      data.add(R2C(toGrid(gauss(x, ec.stdv)), toGrid(gauss(y, ec.stdv)), i));
    }
  }
  return (orig, data);
}

void vis(ECParam ec, List<R2C> data, String fn) {
  final colors = List.generate(ec.k, (_) => [randInt(10), randInt(10), randInt(10)]);
  final width = ec.xBox + 2 * ec.stdv;
  final height = ec.yBox + 2 * ec.stdv;
  final im = List.filled(width * height, [9, 9, 9]);
  for (final p in data) {
    final imx = p.x.floor() + ec.stdv;
    final imy = (ec.yBox - p.y).floor() + ec.stdv;
    if (imx >= 0 && imx < width && imy >= 0 && imy < height) {
      im[imy * width + imx] = colors[p.c];
    }
  }
  final out = StringBuffer('P3\n$width $height\n9\n');
  var checksum = 0;
  for (final (i, rgb) in im.indexed) {
    out.write(rgb.join(' '));
    out.write((i + 1) % width == 0 ? '\n' : ' ');
    for (final v in rgb) {
      checksum = (checksum * 31 + v) % 1000003;
    }
  }
  File(fn).writeAsStringSync(out.toString());
  print('Wrote $fn: ${width}x$height, checksum $checksum');
}

String fixed(double v, int width) => v.toStringAsFixed(1).padLeft(width);

void main() {
  const ec = ECParam(6, 30000, 300, 200, 30);

  final (origin, data) = genECData(ec);
  vis(ec, data, 'origin.ppm');
  print('\nData set origins:\n    x      y');
  for (final o in origin) {
    print('${fixed(o.x, 5)}  ${fixed(o.y, 5)}');
  }

  kmpp(ec.k, data);

  print('\nCluster centroids, mean distance from centroid, number of points:');
  print('    x      y  distance  points');
  final (cent, len) = centroids(ec.k, data);
  final dist = List.filled(ec.k, 0.0);
  for (final p in data) {
    dist[p.c] += hypot(p.x - cent[p.c].x, p.y - cent[p.c].y);
  }
  for (var i = 0; i < ec.k; i++) {
    final mean = len[i] == 0 ? 0.0 : dist[i] / len[i];
    print('${fixed(cent[i].x, 5)}  ${fixed(cent[i].y, 5)}  ${fixed(mean, 8)}  ${'${len[i]}'.padLeft(6)}');
  }
  print('');
  vis(ec, data, 'clusters.ppm');
}
