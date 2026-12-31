// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Linq;

Console.OutputEncoding = new System.Text.UTF8Encoding(false);
int n = 5;

var identity =
    Enumerable.Range(0, n).Select(i => Enumerable.Repeat(0, n).Select((z,j) => j == i ? 1 : 0).ToList()).ToList();
Console.Write("\nIdentity_Matrix_n5: \n\n");
foreach (var row in identity)
{
    Console.Write("[" + string.Join(", ", row) + "]\n");
}
