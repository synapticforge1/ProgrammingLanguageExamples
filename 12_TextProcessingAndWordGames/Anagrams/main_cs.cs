// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

var anagram = new Dictionary<string, List<string>>();
var order = new List<string>();   // keys in first-seen order, so the output is deterministic
foreach (var word in File.ReadAllLines("rsc/unixdict.txt"))
{
    if (word.Length == 0) continue;
    var chars = word.ToCharArray();
    Array.Sort(chars);
    var key = new string(chars);
    if (!anagram.TryGetValue(key, out var list))
    {
        list = new List<string>();
        anagram[key] = list;
        order.Add(key);
    }
    list.Add(word);
}
int count = anagram.Values.Max(l => l.Count);
foreach (var key in order)
{
    var ana = anagram[key];
    if (ana.Count >= count)
        Console.WriteLine("[" + string.Join(", ", ana.Select(w => "'" + w + "'")) + "]");
}
