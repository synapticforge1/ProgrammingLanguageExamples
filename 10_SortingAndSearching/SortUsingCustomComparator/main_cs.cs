// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Linq;

var strings = new[] { "Here", "are", "some", "sample", "strings", "to", "be", "sorted" };
Array.Sort(strings, (l, r) =>
{
    if (l.Length != r.Length) return r.Length.CompareTo(l.Length);
    return string.Compare(l, r, StringComparison.OrdinalIgnoreCase);
});
Console.WriteLine(string.Join(" ", strings));
