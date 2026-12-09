List<List<int>> cartesianProduct(List<List<int>> lists) {
  List<List<int>> res = [];
  Iterator<List<int>> listIter = lists.iterator;
  if (listIter.moveNext()) {
    List<int> firstList = listIter.current;
    for (var i in firstList) {
      res.add([i]);
    }
  }
  while (listIter.moveNext()) {
    List<int> l = listIter.current;
    List<List<int>> tmp = [];
    for (List<int> r in res) {
      for (var el in l) {
        List<int> tmpEl = List.from(r);
        tmpEl.add(el);
        tmp.add(tmpEl);
      }
    }
    res = tmp;
  }
  return res;
}

void main() {
  List<List<List<int>>> cases = [
    [
      [1, 2],
      [3, 4]
    ],
    [
      [3, 4],
      [1, 2]
    ],
    [
      [1, 2],
      []
    ],
    [
      [],
      [1, 2]
    ],
    [
      [1776, 1789],
      [7, 12],
      [4, 14, 23],
      [0, 1]
    ],
    [
      [1, 2, 3],
      [30],
      [500, 100]
    ],
    [
      [1, 2, 3],
      [],
      [500, 100]
    ],
  ];
  for (List<List<int>> case in cases) {
    print(
      "${case.map((c) => c.toString()).join(" × ")}\n${cartesianProduct(case)}\n"
    );
  }
}