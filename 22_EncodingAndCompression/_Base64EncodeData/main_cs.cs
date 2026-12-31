// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (reads the saved rsc/favicon.ico instead of downloading it; top-level statements). See ATTRIBUTION.md.
using System;
using System.IO;

var input = File.ReadAllBytes("rsc/favicon.ico");
var output = Convert.ToBase64String(input);
Console.WriteLine(output);
