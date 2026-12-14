// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;

List<int> list = new List<int>();

list.Add(1);
list.Add(3);

list[0] = 2;

Console.WriteLine(list[0]);
