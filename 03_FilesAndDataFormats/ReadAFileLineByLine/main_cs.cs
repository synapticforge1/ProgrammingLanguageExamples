// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.IO;

foreach (string readLine in File.ReadLines("rsc/input.txt"))
    Console.WriteLine(readLine.Trim());
