// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Text.RegularExpressions;

string str = "This is a string";

if (new Regex("string$").IsMatch(str)) {
    Console.WriteLine("Ends with string.");
}

str = new Regex(" a ").Replace(str, " another ");
Console.WriteLine(str);
