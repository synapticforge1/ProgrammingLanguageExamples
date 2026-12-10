// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Transliterated from main_py.py (Rosetta Code's C# section has no standalone program for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

static Dictionary<char, int> GetCounts(string s)
{
    var counts = new Dictionary<char, int>();
    foreach (var c in s)
        counts[c] = counts.GetValueOrDefault(c) + 1;
    return counts;
}

var chars = "NDEOKGELW".ToLowerInvariant();
var gridCount = GetCounts(chars);
var mid = chars[4];

var words = File.ReadAllText("rsc/unixdict.txt")
    .ToLowerInvariant()
    .Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries)
    .Where(w => w.Length > 2 && w.Length < 10);

var found = new List<string>();
foreach (var word in words)
{
    if (!word.Contains(mid)) continue;
    if (GetCounts(word).All(kv => gridCount.GetValueOrDefault(kv.Key) >= kv.Value))
        found.Add(word);
}
Console.WriteLine($"Found {found.Count} words:");
foreach (var w in found)
    Console.WriteLine(w);
