// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Linq;

int[] arg = { 1, 2, 3, 4 };
int sum = arg.Sum();
int prod = arg.Aggregate((runningProduct, nextFactor) => runningProduct * nextFactor);
Console.WriteLine(sum);
Console.WriteLine(prod);
