// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);
foreach (var s in new[] { "http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35" })
    Console.WriteLine(Decode(s));

static string Decode(string uri)
{
    return Uri.UnescapeDataString(uri);
}
