// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;

static string Tf(bool b) => b ? "True" : "False";

var s1 = "abracadabra";
var s2 = "abra";
Console.WriteLine($"{s1} begins with {s2}: {Tf(s1.StartsWith(s2))}");
Console.WriteLine($"{s1} ends with {s2}: {Tf(s1.EndsWith(s2))}");
if (s1.Contains(s2))
{
    var indices = new List<int>();
    int loc = s1.IndexOf(s2);
    while (loc != -1)
    {
        indices.Add(loc);
        loc = s1.IndexOf(s2, loc + 1);
    }
    Console.WriteLine($"{s1} contains {s2} at these indices: {string.Join(", ", indices)}");
}
else
{
    Console.WriteLine($"{s1} does not contain {s2}.");
}
