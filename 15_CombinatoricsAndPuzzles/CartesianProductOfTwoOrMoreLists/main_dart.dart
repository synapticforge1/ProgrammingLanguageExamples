// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
List<List<int>> cartesianProduct(List<List<int>> lists) {
  List<List<int>> res = [];
  Iterator<List<int>> listIter = lists.iterator;
  if (!listIter.moveNext()) return res;
  for (int i in listIter.current) {
    res.add([i]);
  }
  while (listIter.moveNext()) {
    List<List<int>> tmp = [];
    for (List<int> r in res) {
      for (int el in listIter.current) {
        tmp.add([...r, el]);
      }
    }
    res = tmp;
  }
  return res;
}

void main() {
  List<List<List<int>>> cases = [
    [[1, 2], [3, 4]],
    [[3, 4], [1, 2]],
    [[1, 2], []],
    [[], [1, 2]],
    [[1776, 1789], [7, 12], [4, 14, 23], [0, 1]],
    [[1, 2, 3], [30], [500, 100]],
    [[1, 2, 3], [], [500, 100]],
  ];
  for (List<List<int>> c in cases) {
    print(c.map((l) => l.toString()).join(' x '));
    print(cartesianProduct(c));
    print('');
  }
}
