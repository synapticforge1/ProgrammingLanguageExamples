// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;

// Dictionary<string, T> as on the task page; insertion order is kept when nothing is removed.
var olympicMedals = new Dictionary<string, (int Gold, int Silver, int Bronze)>();
olympicMedals["United States"] = (1072, 859, 749);
olympicMedals["Soviet Union"] = (473, 376, 355);
olympicMedals.Add("Great Britain", (246, 276, 284));
olympicMedals.Add("Germany", (252, 260, 270));

foreach (var (country, medals) in olympicMedals)
    Console.WriteLine($"{country}: Triple(gold={medals.Gold}, silver={medals.Silver}, bronze={medals.Bronze})");
