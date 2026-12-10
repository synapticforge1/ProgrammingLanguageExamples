// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Text.RegularExpressions;

var text = File.ReadAllText("rsc/les_mis_135-0.txt").ToLowerInvariant();
// Letters, digits and underscore (Unicode-aware, like Python's \w)
var index = new Dictionary<string, int>();
var words = new List<string>();
var counts = new List<int>();
foreach (Match m in Regex.Matches(text, @"[\p{L}\p{N}_]+"))
{
    if (index.TryGetValue(m.Value, out var i)) counts[i]++;
    else
    {
        index[m.Value] = words.Count;
        words.Add(m.Value);
        counts.Add(1);
    }
}
// OrderByDescending is stable, so ties keep first-seen order
var top = Enumerable.Range(0, words.Count).OrderByDescending(i => counts[i]).Take(10);
Console.WriteLine($"{"WORD",10} {"COUNT",6}");
foreach (var i in top)
    Console.WriteLine($"{words[i],10} {counts[i],6}");
