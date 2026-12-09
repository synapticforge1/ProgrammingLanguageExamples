// Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
// Written for this collection from the task description (Rosetta Code has no Dart solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
// merge two sorted lists
List<int> strandSortRange(List<int> x, List<int> y) {
  final out = <int>[];
  var i = 0, j = 0;
  while (i < x.length && j < y.length) {
    out.add(x[i] <= y[j] ? x[i++] : y[j++]);
  }
  while (i < x.length) out.add(x[i++]);
  while (j < y.length) out.add(y[j++]);
  return out;
}

// repeatedly pull an ascending strand out of the input and merge it into the result
void strandSort(List<int> a) {
  var rem = List<int>.from(a);
  var res = <int>[];
  while (rem.isNotEmpty) {
    final sub = <int>[rem[0]];
    final keep = <int>[];
    for (var i = 1; i < rem.length; i++) {
      if (rem[i] >= sub.last) {
        sub.add(rem[i]);
      } else {
        keep.add(rem[i]);
      }
    }
    rem = keep;
    res = strandSortRange(res, sub);
  }
  for (var i = 0; i < a.length; i++) {
    a[i] = res[i];
  }
}

void main() {
  final a = <int>[4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
  print(a.join(' '));
  strandSort(a);
  print(a.join(' '));
}
