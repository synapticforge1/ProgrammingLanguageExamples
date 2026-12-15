// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Linq;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);
foreach (string s in new[] { "Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢" })
{
    int byteLength = Encoding.UTF8.GetByteCount(s);
    int charLength = s.EnumerateRunes().Count(); // s.Length counts UTF-16 units
    Console.WriteLine($"{s}: {byteLength} bytes, {charLength} characters");
}
