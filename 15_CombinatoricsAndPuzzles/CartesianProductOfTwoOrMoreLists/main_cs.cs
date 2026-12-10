// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;

static List<List<int>> CartesianProduct(List<List<int>> lists)
{
    var res = new List<List<int>>();
    if (lists.Count == 0) return res;
    foreach (var i in lists[0]) res.Add(new List<int> { i });
    foreach (var l in lists.Skip(1))
    {
        var tmp = new List<List<int>>();
        foreach (var r in res)
            foreach (var el in l)
            {
                var tmpEl = new List<int>(r) { el };
                tmp.Add(tmpEl);
            }
        res = tmp;
    }
    return res;
}

static string Show(List<int> l) => "[" + string.Join(", ", l) + "]";

var cases = new List<List<List<int>>>
{
    new() { new() { 1, 2 }, new() { 3, 4 } },
    new() { new() { 3, 4 }, new() { 1, 2 } },
    new() { new() { 1, 2 }, new() },
    new() { new(), new() { 1, 2 } },
    new() { new() { 1776, 1789 }, new() { 7, 12 }, new() { 4, 14, 23 }, new() { 0, 1 } },
    new() { new() { 1, 2, 3 }, new() { 30 }, new() { 500, 100 } },
    new() { new() { 1, 2, 3 }, new(), new() { 500, 100 } },
};
foreach (var c in cases)
{
    Console.WriteLine(string.Join(" x ", c.Select(Show)));
    Console.WriteLine("[" + string.Join(", ", CartesianProduct(c).Select(Show)) + "]");
    Console.WriteLine();
}
