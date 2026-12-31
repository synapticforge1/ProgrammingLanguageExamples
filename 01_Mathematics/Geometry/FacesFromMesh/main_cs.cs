// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Transliterated from main_ts.ts (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

static bool RotationEqual(int[] a, int[] b)
{
    int n = a.Length;
    for (int r = 0; r < n; r++)
    {
        bool ok = true;
        for (int i = 0; i < n; i++)
        {
            if (a[(r + i) % n] != b[i]) { ok = false; break; }
        }
        if (ok) return true;
    }
    return false;
}

// Checks if two perimeters are equal by rotation or reflection.
static bool PerimEqual(int[] p1, int[] p2)
{
    if (p1.Length != p2.Length) return false;
    if (!p1.ToHashSet().SetEquals(p2)) return false;
    if (RotationEqual(p1, p2)) return true;
    return RotationEqual(p1, p2.Reverse().ToArray());
}

static List<(int, int)> SortedEdges((int, int)[] e) =>
    e.OrderBy(x => x.Item1).ThenBy(x => x.Item2).ToList();

// Converts a collection of edges into an ordered perimeter sequence; null when the format is invalid.
static List<int>? EdgeToPeriphery((int, int)[] e)
{
    var edges = SortedEdges(e);
    if (edges.Count == 0) return new List<int>();
    var first = edges[0];
    edges.RemoveAt(0);
    var p = new List<int> { first.Item1, first.Item2 };
    int last = first.Item2;
    while (edges.Count > 0)
    {
        bool found = false;
        for (int n = 0; n < edges.Count; n++)
        {
            var (i, j) = edges[n];
            if (i == last)
            {
                p.Add(j); last = j; edges.RemoveAt(n); found = true; break;
            }
            else if (j == last)
            {
                p.Add(i); last = i; edges.RemoveAt(n); found = true; break;
            }
        }
        if (!found) return null;
    }
    p.RemoveAt(p.Count - 1);
    return p;
}

Console.WriteLine("Perimeter format equality checks:");
var eqChecks = new (string, int[], string, int[])[]
{
    ("Q", new[] { 8, 1, 3 }, "R", new[] { 1, 3, 8 }),
    ("U", new[] { 18, 8, 14, 10, 12, 17, 19 }, "V", new[] { 8, 14, 10, 12, 17, 19, 18 }),
};
foreach (var (n1, p1, n2, p2) in eqChecks)
{
    Console.WriteLine($"  {n1} {(PerimEqual(p1, p2) ? "==" : "!=")} {n2}");
}

Console.WriteLine("\nEdge to perimeter format translations:");
var edgeD = new (string, (int, int)[])[]
{
    ("E", new[] { (1, 11), (7, 11), (1, 7) }),
    ("F", new[] { (11, 23), (1, 17), (17, 23), (1, 11) }),
    ("G", new[] { (8, 14), (17, 19), (10, 12), (10, 14), (12, 17), (8, 18), (18, 19) }),
    ("H", new[] { (1, 3), (9, 11), (3, 11), (1, 11) }),
};
foreach (var (name, edges) in edgeD)
{
    var result = EdgeToPeriphery(edges);
    var shown = string.Join(", ", SortedEdges(edges).Select(x => $"({x.Item1}, {x.Item2})"));
    var text = result == null ? ">>>Error! Invalid edge format<<<" : "[" + string.Join(", ", result) + "]";
    Console.WriteLine($"  {name}: {{{shown}}}\n     -> {text}");
}
