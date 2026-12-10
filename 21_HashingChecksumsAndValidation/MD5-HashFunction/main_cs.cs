// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Written for this collection from the task description, using System.Security.Cryptography (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Security.Cryptography;
using System.Text;

string input = "Hello, World!";
byte[] digest = MD5.HashData(Encoding.UTF8.GetBytes(input));
Console.WriteLine($"Original Text: {input}");
Console.WriteLine($"MD5 Hash:      {Convert.ToHexString(digest).ToLowerInvariant()}");
