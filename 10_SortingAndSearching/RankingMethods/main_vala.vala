// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Transliterated from main_rs.rs (Rosetta Code has no Vala solution in this format). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    int[] score = {44, 42, 42, 41, 41, 41, 39};
    string[] who = {"Solomon", "Jason", "Errol", "Garry", "Bernard", "Barry", "Stephen"};
    string[] names = {"scRank", "mcRank", "dRank", "oRank", "fRank"};
    int n = score.length;
    print("\nScores to be ranked (best first):\n");
    for (int i = 0; i < n; i++)
        print("        %d %s\n", score[i], who[i]);
    for (int m = 0; m < 5; m++) {
        print("\n%s:\n", names[m]);
        int dense = 0;
        for (int i = 0; i < n; i++) {
            int lo = i, hi = i;
            while (lo > 0 && score[lo - 1] == score[i]) lo--;
            while (hi < n - 1 && score[hi + 1] == score[i]) hi++;  // tied run [lo, hi]
            if (i == lo) dense++;
            if (m == 4) {
                print("  %3.1f, [%d, '%s']\n", (lo + hi + 2) / 2.0, score[i], who[i]);
            } else {
                int rank = m == 0 ? lo + 1 : m == 1 ? hi + 1 : m == 2 ? dense : i + 1;
                print("  %3d, [%d, '%s']\n", rank, score[i], who[i]);
            }
        }
    }
}
