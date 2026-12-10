// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

static SortedDictionary<TItem, int> GetFrequencies<TItem>(IEnumerable<TItem> items) where TItem : notnull
{
    var dictionary = new SortedDictionary<TItem, int>();
    foreach (var item in items)
    {
        if (dictionary.ContainsKey(item))
        {
            dictionary[item]++;
        }
        else
        {
            dictionary[item] = 1;
        }
    }
    return dictionary;
}

var file = "rsc/unixdict.txt";
if (File.Exists(file))
{
    var text = File.ReadAllText(file).ToLowerInvariant();
    foreach (var entry in GetFrequencies(text.Where(c => c >= 'a' && c <= 'z')))
    {
        Console.WriteLine("{0}={1}", entry.Key, entry.Value);
    }
}
