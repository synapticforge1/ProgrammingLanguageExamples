// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Transliterated from main_rs.rs (Rosetta Code has no Dart solution in this format). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
  final scores = [
    [44, "Solomon"], [42, "Jason"], [42, "Errol"], [41, "Garry"],
    [41, "Bernard"], [41, "Barry"], [39, "Stephen"],
  ];
  final n = scores.length;
  final names = ["scRank", "mcRank", "dRank", "oRank", "fRank"];
  print("\nScores to be ranked (best first):");
  for (final e in scores) {
    print("        ${e[0]} ${e[1]}");
  }
  for (var m = 0; m < 5; m++) {
    print("\n${names[m]}:");
    var dense = 0;
    for (var i = 0; i < n; i++) {
      var lo = i, hi = i;
      while (lo > 0 && scores[lo - 1][0] == scores[i][0]) lo--;
      while (hi < n - 1 && scores[hi + 1][0] == scores[i][0]) hi++; // tied run [lo, hi]
      if (i == lo) dense++;
      final String rank;
      if (m == 4) {
        rank = ((lo + hi + 2) / 2).toStringAsFixed(1).padLeft(3);
      } else {
        final r = m == 0 ? lo + 1 : m == 1 ? hi + 1 : m == 2 ? dense : i + 1;
        rank = r.toString().padLeft(3);
      }
      print("  $rank, [${scores[i][0]}, '${scores[i][1]}']");
    }
  }
}
