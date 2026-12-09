// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static int Cmp(int[] a, int[] b)
{
    int n = Math.Min(a.Length, b.Length);
    for (int i = 0; i < n; i++)
    {
        if (a[i] != b[i]) return a[i] > b[i] ? 1 : -1;
    }
    return a.Length.CompareTo(b.Length);
}

int[][] lists =
{
    new[] {1, 2, 3, 4, 5}, new[] {1, 2, 1, 5, 2, 2}, new[] {1, 2, 1, 5, 2}, new[] {1, 2, 1, 5, 2},
    new[] {1, 2, 1, 3, 2}, new[] {1, 2, 0, 4, 4, 0, 0, 0}, new[] {1, 2, 0, 4, 4, 1, 0, 0},
};
for (int i = 0; i < lists.Length; i++)
    Console.WriteLine($"list{i + 1} : [{string.Join(", ", lists[i])}]");
Console.WriteLine();
for (int i = 0; i + 1 < lists.Length; i++)
    Console.WriteLine($"list{i + 1} > list{i + 2} = {(Cmp(lists[i], lists[i + 1]) > 0 ? "True" : "False")}");
