// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and a console program. See ATTRIBUTION.md.
using System;
using System.Security.Cryptography;
using System.Text;

var input = new UTF8Encoding().GetBytes("Ars longa, vita brevis");
var output = SHA1.HashData(input);
Console.WriteLine(BitConverter.ToString(output).Replace("-", "").ToLowerInvariant());
