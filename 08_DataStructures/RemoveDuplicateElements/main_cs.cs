// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;

object[] items = { 1, 2, 3, "a", "b", "c", 2, 3, 4, "b", "c", "d" };
object[] unique = items.Distinct().ToArray();
Console.WriteLine("[" + string.Join(", ", unique.Select(x => x is string ? "'" + x + "'" : x.ToString())) + "]");
