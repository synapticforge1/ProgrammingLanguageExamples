// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;

static string Repr(List<int> x) => "[" + string.Join(", ", x) + "]";
static string ReprAll(List<List<int>> r) => "[" + string.Join(", ", r.Select(Repr)) + "]";

static List<List<int>> PowersetList(List<int> s)
{
    var r = new List<List<int>> { new List<int>() };
    foreach (var e in s)
    {
        Console.WriteLine($"r: {ReprAll(r),-55} e: {e}");
        r.AddRange(r.Select(x => new List<int>(x) { e }).ToList());
    }
    return r;
}

var s = new List<int> { 0, 1, 2, 3 };
var result = PowersetList(s);
Console.WriteLine($"\npowersetlist({Repr(s)}) =\n  {ReprAll(result)}");
