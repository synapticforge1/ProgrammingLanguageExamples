// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

public class TrimExample
{
    public static void Main(String[] args)
    {
        const string toTrim = " \t \r \n String with spaces  \t  \r  \n  ";
        Console.WriteLine(Wrap(toTrim));
        Console.WriteLine(Wrap(toTrim.TrimStart()));
        Console.WriteLine(Wrap(toTrim.TrimEnd()));
        Console.WriteLine(Wrap(toTrim.Trim()));
    }

    private static string Wrap(string s)
    {
        return "'" + s.Replace("\t", "\\t").Replace("\r", "\\r").Replace("\n", "\\n") + "'";
    }
}
