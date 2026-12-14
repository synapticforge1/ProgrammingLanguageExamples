// Rosetta Code: Array length - https://rosettacode.org/wiki/Array_length
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

class Program
{
    public static void Main()
    {
        var array = new[] { "foo", "bar", "baz", "biff" };
        Console.WriteLine($"the array has {array.Length} elements");
    }
}
