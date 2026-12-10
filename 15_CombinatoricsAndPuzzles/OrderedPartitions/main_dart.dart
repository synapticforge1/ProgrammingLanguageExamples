// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Transliterated from main_kt.kt (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
bool nextPerm(List<int> perm) {
  final size = perm.length;
  var k = -1;
  for (var i = size - 2; i >= 0; i--) {
    if (perm[i] < perm[i + 1]) {
      k = i;
      break;
    }
  }
  if (k == -1) return false; // last permutation
  for (var l = size - 1; l >= k; l--) {
    if (perm[k] < perm[l]) {
      final temp = perm[k];
      perm[k] = perm[l];
      perm[l] = temp;
      var m = k + 1;
      var n = size - 1;
      while (m < n) {
        final temp2 = perm[m];
        perm[m++] = perm[n];
        perm[n--] = temp2;
      }
      break;
    }
  }
  return true;
}

bool isMonotonic(List<int> list) {
  for (var i = 1; i < list.length; i++) {
    if (list[i] < list[i - 1]) return false;
  }
  return true;
}

void partitions(List<int> sizes) {
  print('\npartitions($sizes) -> \n');
  final totalSize = sizes.fold(0, (a, b) => a + b);
  final perm = List<int>.generate(totalSize, (i) => i + 1);

  do {
    final partition = <List<int>>[];
    var sum = 0;
    var isValid = true;
    for (final size in sizes) {
      final sl = perm.sublist(sum, sum + size);
      if (!isMonotonic(sl)) {
        isValid = false;
        break;
      }
      partition.add(sl);
      sum += size;
    }
    if (isValid) print('    $partition');
  } while (nextPerm(perm));
}

void main() {
  print('Tests of the partitions function:');
  partitions([2, 0, 2]);
  partitions([1, 1, 1]);
}
