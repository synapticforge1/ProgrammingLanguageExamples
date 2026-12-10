// Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Security.Cryptography;
using System.Text;

var buffer = Encoding.UTF8.GetBytes("Rosetta code");
var hash = SHA256.HashData(buffer);
Console.WriteLine(Convert.ToHexString(hash).ToLowerInvariant());
