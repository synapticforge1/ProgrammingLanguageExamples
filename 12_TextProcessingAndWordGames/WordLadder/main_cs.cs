// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Transliterated from main_cpp.cpp (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

// Returns true if strings s1 and s2 differ by one character.
static bool OneAway(string s1, string s2)
{
    if (s1.Length != s2.Length) return false;
    int diff = 0;
    for (int i = 0; i < s1.Length; i++)
        if (s1[i] != s2[i] && ++diff > 1) return false;
    return diff == 1;
}

// Breadth-first search over the words of the same length, neighbours in word-list order.
static void WordLadder(List<string> words, string from, string to)
{
    var poss = words.Where(w => w.Length == from.Length).ToList();
    var queue = new List<List<string>> { new List<string> { from } };
    for (int head = 0; head < queue.Count; head++)
    {
        var curr = queue[head];
        var last = curr[curr.Count - 1];
        var next = poss.Where(w => OneAway(w, last)).ToList();
        if (next.Contains(to))
        {
            Console.WriteLine(string.Join(" -> ", curr.Append(to)));
            return;
        }
        poss = poss.Where(w => !OneAway(w, last)).ToList();
        foreach (var w in next) queue.Add(new List<string>(curr) { w });
    }
    Console.WriteLine($"{from} can not be turned into {to}");
}

var words = File.ReadAllLines("rsc/unixdict.txt")
    .Select(w => w.Trim().ToLowerInvariant())
    .Where(w => w.Length > 0)
    .ToList();
foreach (var (a, b) in new[] { ("boy", "man"), ("girl", "lady"), ("john", "jane"), ("alien", "drool"), ("child", "adult") })
    WordLadder(words, a, b);
