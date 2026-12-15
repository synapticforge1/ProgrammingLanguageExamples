// Rosetta Code: String prepend - https://rosettacode.org/wiki/String_prepend
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

namespace PrependString
{
    class Program
    {
        static void Main(string[] args)
        {
            string str = "12345678";
            str = "0" + str;
            Console.WriteLine(str);
        }
    }
}
