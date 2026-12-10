// Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string[] names = { "Baker", "Cooper", "Fletcher", "Miller", "Smith" };

static IEnumerable<int[]> Permutations(int[] items, int k = 0)
{
    if (k == items.Length - 1)
    {
        yield return (int[])items.Clone();
        yield break;
    }
    for (int i = k; i < items.Length; i++)
    {
        (items[k], items[i]) = (items[i], items[k]);
        foreach (var p in Permutations(items, k + 1)) yield return p;
        (items[k], items[i]) = (items[i], items[k]);
    }
}

bool found = false;
foreach (var p in Permutations(new[] { 1, 2, 3, 4, 5 }))
{
    int b = p[0], c = p[1], f = p[2], m = p[3], s = p[4];
    if (5 != b && 1 != c && 1 != f && 5 != f && c < m && 1 < Math.Abs(s - f) && 1 < Math.Abs(c - f))
    {
        for (int i = 0; i < names.Length; i++) Console.WriteLine($"{names[i]} {p[i]}");
        found = true;
        break;
    }
}
if (!found) Console.WriteLine("No solution found.");
