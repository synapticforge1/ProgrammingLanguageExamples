// JRMHybridSort - hybrid sort benchmark (original work; not a Rosetta Code task)
// Transliterated from main_py.py.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or Int32List.sort() otherwise.
import 'dart:io';
import 'dart:typed_data';

void builtinSort(Int32List a) => a.sort();

void radixSort(Int32List a, int mx) {
  final n = a.length;
  var src = a;
  var dst = Int32List(n);
  for (var shift = 0; shift < 32 && (mx >> shift) > 0; shift += 8) {
    final cnt = List<int>.filled(257, 0);
    for (var i = 0; i < n; i++) {
      cnt[((src[i] >> shift) & 255) + 1]++;
    }
    for (var i = 0; i < 256; i++) {
      cnt[i + 1] += cnt[i];
    }
    for (var i = 0; i < n; i++) {
      final k = (src[i] >> shift) & 255;
      dst[cnt[k]++] = src[i];
    }
    final t = src;
    src = dst;
    dst = t;
  }
  if (!identical(src, a)) a.setAll(0, src);
}

void engineSort(Int32List a) {
  final n = a.length;
  var isSorted = true, isRev = true;
  var mn = a[0], mx = a[0];
  for (var i = 1; i < n; i++) {
    if (a[i] < a[i - 1]) isSorted = false;
    if (a[i] > a[i - 1]) isRev = false;
    if (a[i] < mn) mn = a[i];
    if (a[i] > mx) mx = a[i];
  }
  if (isSorted) return;
  if (isRev) {
    for (var i = 0, j = n - 1; i < j; i++, j--) {
      final t = a[i];
      a[i] = a[j];
      a[j] = t;
    }
    return;
  }
  if (mx - mn < n * 5 && mn >= 0) {
    radixSort(a, mx);
  } else {
    builtinSort(a);
  }
}

void hybridSort(Int32List a) {
  final n = a.length;
  if (n < 10000) {
    builtinSort(a);
    return;
  }
  final f = a[0], m = a[n ~/ 2], l = a[n - 1];
  final structured = (f <= m && m <= l) || (f >= m && m >= l);
  if (structured) {
    builtinSort(a);
  } else {
    engineSort(a);
  }
}

int seed = 0;
int lcg() {
  seed = (seed * 1664525 + 1013904223) & 0xFFFFFFFF;
  return seed;
}

Int32List makeData(int scene, int size) {
  final d = Int32List(size);
  seed = 12345;
  for (var i = 0; i < size; i++) {
    switch (scene) {
      case 0:
        d[i] = 1;
      case 1:
        d[i] = i;
      case 2:
        d[i] = (lcg() >> 8) % (size + 1);
      default:
        d[i] = size - i;
    }
  }
  return d;
}

void main() {
  const sizes = [1000, 10000, 100000, 1000000];
  const scenes = ['ones', 'ascending', 'random', 'descending'];
  const names = ['Int32List_builtin', 'RADIX_ENGINE', 'DART_HYBRID'];
  var ok = true;
  final out = StringBuffer('Algorithm'.padRight(20));
  for (final s in sizes) {
    out.write(' ${s.toString().padRight(10)}');
  }
  print(out);
  for (var sc = 0; sc < 4; sc++) {
    print('\n--- Data: ${scenes[sc]} ---');
    for (var al = 0; al < 3; al++) {
      final row = StringBuffer(names[al].padRight(20));
      for (final n in sizes) {
        final d = makeData(sc, n);
        var sum = 0;
        for (final v in d) {
          sum += v;
        }
        final sw = Stopwatch()..start();
        if (al == 0) {
          builtinSort(d);
        } else if (al == 1) {
          engineSort(d);
        } else {
          hybridSort(d);
        }
        sw.stop();
        var sum2 = 0;
        for (var i = 0; i < n; i++) {
          sum2 += d[i];
          if (i > 0 && d[i] < d[i - 1]) ok = false;
        }
        if (sum != sum2) ok = false;
        row.write((sw.elapsedMicroseconds / 1e6).toStringAsFixed(4).padRight(11));
      }
      print(row);
    }
  }
  if (!ok) {
    print('verified: FAILED');
    exit(1);
  }
  print('verified: all results sorted');
}
