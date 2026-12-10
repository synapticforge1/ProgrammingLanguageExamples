// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_py.py.
// Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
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

// Park-Miller "minstd": state starts at 1 for each size.
int seed = 0;
int minstd() {
  seed = seed * 48271 % 2147483647;
  return seed;
}

Int32List makeData(int scene, int size) {
  final d = Int32List(size);
  seed = 1;
  for (var i = 0; i < size; i++) {
    switch (scene) {
      case 0:
        d[i] = 1;
      case 1:
        d[i] = i;
      case 2:
        d[i] = minstd() % (size + 1);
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
  final out = StringBuffer('Algorithm'.padRight(20));
  for (final s in sizes) {
    out.write(' ${s.toString().padRight(10)}');
  }
  stderr.writeln(out);
  for (var sc = 0; sc < 4; sc++) {
    stderr.writeln('\n--- Data: ${scenes[sc]} ---');
    final first = List<Int32List?>.filled(4, null); // the first algorithm's result for each size
    final agree = List<bool>.filled(4, true); // every result so far sorted and equal to the first
    for (var al = 0; al < 3; al++) {
      final row = StringBuffer(names[al].padRight(20));
      for (var si = 0; si < 4; si++) {
        final n = sizes[si];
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
          if (i > 0 && d[i] < d[i - 1]) agree[si] = false;
        }
        if (sum != sum2) agree[si] = false;
        if (al == 0) {
          first[si] = d;
        } else {
          final f = first[si]!;
          for (var i = 0; i < n; i++) {
            if (d[i] != f[i]) {
              agree[si] = false;
              break;
            }
          }
        }
        row.write((sw.elapsedMicroseconds / 1e6).toStringAsFixed(4).padRight(11));
      }
      stderr.writeln(row);
    }
    for (var si = 0; si < 4; si++) {
      final n = sizes[si];
      if (!agree[si]) {
        print('MISMATCH in ${scenes[sc]} $n');
        exit(1);
      }
      final f = first[si]!;
      var sum = 0;
      for (final v in f) {
        sum += v;
      }
      print('${scenes[sc].padRight(10)} ${n.toString().padLeft(7)}: sorted, sum $sum, min ${f[0]}, max ${f[n - 1]}');
    }
  }
  print('All sorts agree.');
}
