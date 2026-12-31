// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart prints a double like Python (1.0, -0.0, -8.0), so the rows are printed with toString.
void toReducedRowEchelonForm(List<List<double>> M) {
  if (M.isEmpty) return;
  var lead = 0;
  final rowCount = M.length;
  final columnCount = M[0].length;
  for (var r = 0; r < rowCount; r++) {
    if (lead >= columnCount) {
      return;
    }
    var i = r;
    while (M[i][lead] == 0) {
      i++;
      if (i == rowCount) {
        i = r;
        lead++;
        if (columnCount == lead) {
          return;
        }
      }
    }
    final t = M[i];
    M[i] = M[r];
    M[r] = t;
    var lv = M[r][lead];
    M[r] = [for (final mrx in M[r]) mrx / lv];
    for (i = 0; i < rowCount; i++) {
      if (i != r) {
        lv = M[i][lead];
        final pr = M[r];
        final row = M[i];
        M[i] = [for (var j = 0; j < row.length; j++) row[j] - lv * pr[j]];
      }
    }
    lead++;
  }
}

void main() {
  final mtx = <List<double>>[
    [1, 2, -1, -4],
    [2, 3, -1, -11],
    [-2, 0, -3, 22],
  ];
  toReducedRowEchelonForm(mtx);
  for (final rw in mtx) {
    print('[${rw.join(', ')}]');
  }
}
