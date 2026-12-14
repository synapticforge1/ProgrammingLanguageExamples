// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (top-level statements; EscapeDataString keeps "-._~", so those are escaped too). See ATTRIBUTION.md.
using System;

Console.OutputEncoding = new System.Text.UTF8Encoding(false);

static string Encode(string uri)
{
    return Uri.EscapeDataString(uri).Replace("-", "%2D").Replace(".", "%2E").Replace("_", "%5F").Replace("~", "%7E");
}

Console.WriteLine(Encode("http://foo bar/"));
Console.WriteLine(Encode("Hello, World! ~-._*'()+ é€"));
