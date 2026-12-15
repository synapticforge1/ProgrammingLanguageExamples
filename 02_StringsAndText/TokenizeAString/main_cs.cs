// Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

string str = "Hello,How,Are,You,Today";
string[] strings = str.Split(',');
Console.WriteLine(String.Join(".", strings));
