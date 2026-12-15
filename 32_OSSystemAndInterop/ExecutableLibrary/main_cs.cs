// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Transliterated from main_java.java (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
using System;
using System.Collections.Generic;
using System.Linq;

// ---- the client (top-level statements) ----
libraryMain();

const int upto = 100000;
var freq = new Dictionary<int, int>();
for (long n = 1; n < upto; n++)
{
    int len = hailstone(n).Count;
    freq[len] = freq.GetValueOrDefault(len) + 1;
}
int bestLen = 0, best = 0;
foreach (var kv in freq)
    if (kv.Value > best) { best = kv.Value; bestLen = kv.Key; }
Console.WriteLine("The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<" + upto + ", is " + bestLen + ". It occurs " + best + " times.");

// ---- the library ----
static List<long> hailstone(long n)
{
    var seq = new List<long> { n };
    while (n > 1)
    {
        n = (n & 1) == 1 ? 3 * n + 1 : n / 2;
        seq.Add(n);
    }
    return seq;
}

static string list(IEnumerable<long> a) => "[" + string.Join(", ", a) + "]";

// The library's own demo.
static void libraryMain()
{
    var h = hailstone(27);
    Console.WriteLine("hailstone(27) has " + h.Count + " elements, starts with " + list(h.Take(4)) + " and ends with " + list(h.TakeLast(4)) + ".");
    int maxLen = 0;
    long maxN = 0;
    for (long i = 1; i < 100000; i++)
    {
        int len = hailstone(i).Count;
        if (len > maxLen) { maxLen = len; maxN = i; }
    }
    Console.WriteLine("Maximum length " + maxLen + " was found for hailstone(" + maxN + ") for numbers <100,000");
}
