// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
namespace SubString
{
    class Program
    {
        static void Main(string[] args)
        {
            string s = "abcdefgh";
            const int n = 2;
            const int m = 3;
            const char c = 'd';
            const string z = "cd";

            // A: starting from n characters in and of m length;
            Console.WriteLine(s.Substring(n - 1, m));
            // B: starting from n characters in, up to the end of the string;
            Console.WriteLine(s.Substring(n - 1, s.Length - (n - 1)));
            // C: whole string minus the last character;
            Console.WriteLine(s.Substring(0, s.Length - 1));
            // D: starting from a known character within the string and of m length;
            Console.WriteLine(s.Substring(s.IndexOf(c), m));
            // E: starting from a known substring within the string and of m length.
            Console.WriteLine(s.Substring(s.IndexOf(z), m));
        }
    }
}
