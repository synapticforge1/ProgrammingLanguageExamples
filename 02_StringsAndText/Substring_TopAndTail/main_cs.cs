// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

foreach (string testString in new[] { "knights", "socks", "brooms" })
{
    Console.WriteLine("['" + testString.Substring(1) + "', '"
        + testString.Substring(0, testString.Length - 1) + "', '"
        + testString.Substring(1, testString.Length - 2) + "']");
}
