// Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const int maxInt = 0x7fffffff;

final supply = [50, 60, 50, 50];
final demand = [30, 20, 70, 30, 60];

final costs = [
  [16, 16, 13, 22, 17],
  [14, 14, 13, 19, 15],
  [19, 19, 20, 23, 50],
  [50, 12, 50, 15, 11],
];

final nRows = supply.length;
final nCols = demand.length;

final rowDone = List<bool>.filled(nRows, false);
final colDone = List<bool>.filled(nCols, false);
final results = List.generate(nRows, (_) => List<int>.filled(nCols, 0));

// penalty, lowest cost and position of the lowest cost for row or column j
List<int> diff(int j, int len, bool isRow) {
  var min1 = maxInt, min2 = maxInt, minP = -1;
  for (var i = 0; i < len; i++) {
    if (isRow ? colDone[i] : rowDone[i]) continue;
    final c = isRow ? costs[j][i] : costs[i][j];
    if (c < min1) {
      min2 = min1;
      min1 = c;
      minP = i;
    } else if (c < min2) {
      min2 = c;
    }
  }
  return [min2 - min1, min1, minP];
}

List<int> maxPenalty(int len1, int len2, bool isRow) {
  var md = -maxInt - 1, pc = -1, pm = -1, mc = -1;
  for (var i = 0; i < len1; i++) {
    if (isRow ? rowDone[i] : colDone[i]) continue;
    final res = diff(i, len2, isRow);
    if (res[0] > md) {
      md = res[0]; // max diff
      pm = i; // pos of max diff
      mc = res[1]; // min cost
      pc = res[2]; // pos of min cost
    }
  }
  return isRow ? [pm, pc, mc, md] : [pc, pm, mc, md];
}

List<int> nextCell() {
  final res1 = maxPenalty(nRows, nCols, true);
  final res2 = maxPenalty(nCols, nRows, false);
  if (res1[3] == res2[3]) return res1[2] < res2[2] ? res1 : res2;
  return res1[3] > res2[3] ? res2 : res1;
}

void main() {
  var supplyLeft = supply.reduce((a, b) => a + b);
  var totalCost = 0;
  while (supplyLeft > 0) {
    final cell = nextCell();
    final r = cell[0], c = cell[1];
    final q = demand[c] < supply[r] ? demand[c] : supply[r];
    demand[c] -= q;
    if (demand[c] == 0) colDone[c] = true;
    supply[r] -= q;
    if (supply[r] == 0) rowDone[r] = true;
    results[r][c] = q;
    supplyLeft -= q;
    totalCost += q * costs[r][c];
  }

  print('    A   B   C   D   E');
  for (var i = 0; i < nRows; i++) {
    final sb = StringBuffer(String.fromCharCode('W'.codeUnitAt(0) + i));
    for (final item in results[i]) {
      sb.write('  ${item.toString().padLeft(2)}');
    }
    print(sb);
  }
  print('\nTotal Cost = $totalCost');
}
