// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Transliterated from main_rs.rs (Rosetta Code has no C# solution in this format). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Globalization;

var scores = new (int Score, string Name)[] {
    (44, "Solomon"), (42, "Jason"), (42, "Errol"), (41, "Garry"), (41, "Bernard"), (41, "Barry"), (39, "Stephen")
};
int n = scores.Length;
string[] names = { "scRank", "mcRank", "dRank", "oRank", "fRank" };
Console.WriteLine("\nScores to be ranked (best first):");
foreach (var e in scores) Console.WriteLine($"        {e.Score} {e.Name}");
for (int m = 0; m < 5; m++)
{
    Console.WriteLine($"\n{names[m]}:");
    int dense = 0;
    for (int i = 0; i < n; i++)
    {
        int lo = i, hi = i;
        while (lo > 0 && scores[lo - 1].Score == scores[i].Score) lo--;
        while (hi < n - 1 && scores[hi + 1].Score == scores[i].Score) hi++; // tied run [lo, hi]
        if (i == lo) dense++;
        string rank;
        if (m == 4) rank = ((lo + hi + 2) / 2.0).ToString("0.0", CultureInfo.InvariantCulture).PadLeft(3);
        else
        {
            int r = m == 0 ? lo + 1 : m == 1 ? hi + 1 : m == 2 ? dense : i + 1;
            rank = r.ToString().PadLeft(3);
        }
        Console.WriteLine($"  {rank}, [{scores[i].Score}, '{scores[i].Name}']");
    }
}
