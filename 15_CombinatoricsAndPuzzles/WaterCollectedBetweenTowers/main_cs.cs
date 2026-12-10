// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Linq;

int[][] towers =
{
    new[] { 1, 5, 3, 7, 2 },
    new[] { 5, 3, 7, 2, 6, 4, 5, 9, 1, 2 },
    new[] { 2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1 },
    new[] { 5, 5, 5, 5 },
    new[] { 5, 6, 7, 8 },
    new[] { 8, 7, 7, 6 },
    new[] { 6, 7, 10, 7, 6 },
};

foreach (var t in towers) WaterCollected(t);

static string List(int[] a) => "[" + string.Join(", ", a) + "]";

static int WaterCollected(int[] tower)
{
    int n = tower.Length;
    var highestLeft = new int[n];
    var highestRight = new int[n];
    for (int i = 1; i < n; i++) highestLeft[i] = Math.Max(highestLeft[i - 1], tower[i - 1]);
    for (int i = n - 2; i >= 0; i--) highestRight[i] = Math.Max(highestRight[i + 1], tower[i + 1]);
    var waterLevel = Enumerable.Range(0, n)
        .Select(i => Math.Max(Math.Min(highestLeft[i], highestRight[i]) - tower[i], 0)).ToArray();
    int total = waterLevel.Sum();
    Console.WriteLine("highest_left:   " + List(highestLeft));
    Console.WriteLine("highest_right:  " + List(highestRight));
    Console.WriteLine("water_level:    " + List(waterLevel));
    Console.WriteLine("tower_level:    " + List(tower));
    Console.WriteLine("total_water:    " + total);
    Console.WriteLine();
    return total;
}
