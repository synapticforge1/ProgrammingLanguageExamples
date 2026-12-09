// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void bubbleSort(List<int> a) {
  var n = a.length;
  while (n != 0) {
    var n2 = 0;
    for (var i = 1; i < n; i++) {
      if (a[i - 1] > a[i]) {
        final t = a[i];
        a[i] = a[i - 1];
        a[i - 1] = t;
        n2 = i;
      }
    }
    n = n2;
  }
}

void insertionSort(List<int> a) {
  for (var index = 1; index < a.length; index++) {
    final value = a[index];
    var sub = index - 1;
    while (sub >= 0 && a[sub] > value) {
      a[sub + 1] = a[sub];
      sub--;
    }
    a[sub + 1] = value;
  }
}

void quickRec(List<int> a, int first, int last) {
  if (last - first < 1) return;
  final pivot = a[first + (last - first) ~/ 2];
  var left = first, right = last;
  while (left <= right) {
    while (a[left] < pivot) {
      left++;
    }
    while (a[right] > pivot) {
      right--;
    }
    if (left <= right) {
      final t = a[left];
      a[left] = a[right];
      a[right] = t;
      left++;
      right--;
    }
  }
  if (first < right) quickRec(a, first, right);
  if (left < last) quickRec(a, left, last);
}

void quickSort(List<int> a) => quickRec(a, 0, a.length - 1);

void radixSort(List<int> a) {
  var max = a.reduce((x, y) => x > y ? x : y);
  for (var exponent = 1; max ~/ exponent > 0; exponent *= 10) {
    final output = List<int>.filled(a.length, 0);
    final count = List<int>.filled(10, 0);
    for (var i = 0; i < a.length; i++) {
      count[(a[i] ~/ exponent) % 10]++;
    }
    for (var i = 1; i <= 9; i++) {
      count[i] += count[i - 1];
    }
    for (var i = a.length - 1; i >= 0; i--) {
      final t = (a[i] ~/ exponent) % 10;
      output[count[t] - 1] = a[i];
      count[t]--;
    }
    for (var i = 0; i < a.length; i++) {
      a[i] = output[i];
    }
  }
}

void shellSort(List<int> a) {
  for (final gap in [701, 301, 132, 57, 23, 10, 4, 1]) {
    // Marcin Ciura's gap sequence
    for (var i = gap; i < a.length; i++) {
      final temp = a[i];
      var j = i;
      while (j >= gap && a[j - gap] > temp) {
        a[j] = a[j - gap];
        j -= gap;
      }
      a[j] = temp;
    }
  }
}

List<int> ones(int n) => List<int>.filled(n, 1);

List<int> ascending(int n) => List<int>.generate(n, (i) => i + 1);

// Fixed-seed LCG so every language produces the same sequence
List<int> random(int n) {
  var state = 12345;
  return List<int>.generate(n, (_) {
    state = (state * 1103515245 + 12345) & 0x7fffffff;
    return 1 + (state >> 8) % (10 * n);
  });
}

void main() {
  final lengths = [1, 10, 100, 300];
  final sorts = <(String, void Function(List<int>))>[
    ('Bubble', bubbleSort),
    ('Insert', insertionSort),
    ('Quick', quickSort),
    ('Radix', radixSort),
    ('Shell', shellSort),
  ];
  final sequences = <(String, List<int> Function(int))>[
    ('All Ones', ones),
    ('Ascending', ascending),
    ('Random', random),
  ];
  for (final n in lengths) {
    for (final (seqTitle, make) in sequences) {
      for (final (sortTitle, sort) in sorts) {
        final a = make(n);
        final sw = Stopwatch()..start();
        sort(a);
        sw.stop();
        var ok = true;
        var sum = 0;
        for (var i = 0; i < a.length; i++) {
          if (i > 0 && a[i - 1] > a[i]) ok = false;
          sum += a[i];
        }
        print('$seqTitle $sortTitle n=$n sorted=$ok sum=$sum');
        stderr.writeln('time $seqTitle $sortTitle n=$n: ${sw.elapsedMicroseconds} us');
      }
    }
  }
}
