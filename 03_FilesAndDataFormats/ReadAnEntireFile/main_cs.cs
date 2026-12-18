// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
var fileContents = File.ReadAllText("rsc/input.txt");
// Can optionally take a second parameter to specify the encoding, e.g. File.ReadAllText("rsc/input.txt", Encoding.UTF8)
Console.WriteLine(fileContents);
