// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Uses its out parameters.
using System;

int sum, difference;
AddSub(33, 12, out sum, out difference);

Console.WriteLine("33 + 12 = {0}", sum);
Console.WriteLine("33 - 12 = {0}", difference);

static void AddSub(int x, int y, out int sum, out int difference)
{
    sum = x + y;
    difference = x - y;
}
