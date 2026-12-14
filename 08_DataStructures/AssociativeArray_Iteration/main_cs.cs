// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (top-level statements; Dictionary iterates in insertion order when nothing is removed). See ATTRIBUTION.md.
using System;
using System.Collections.Generic;

Dictionary<string, int> assocArray = new Dictionary<string, int>();

assocArray["hello"] = 13;
assocArray.Add("world", 31);
assocArray["!"] = 71;

// iterating over key-value pairs:
foreach (KeyValuePair<string, int> kvp in assocArray)
{
    Console.WriteLine("key = " + kvp.Key + ", value = " + kvp.Value);
}

// iterating over keys:
foreach (string key in assocArray.Keys)
{
    Console.WriteLine("key = " + key);
}
foreach (string key in assocArray.Keys)
{
    Console.WriteLine("key = " + key);
}

// iterating over values:
foreach (int val in assocArray.Values)
{
    Console.WriteLine("value = " + val.ToString());
}
