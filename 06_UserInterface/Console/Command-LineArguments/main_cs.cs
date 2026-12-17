// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

namespace RosettaCode {
    class Program {
        static void Main(string[] args) {
            for (int i = 0; i < args.Length; i++)
                Console.WriteLine(String.Format("argument #{0} is {1}", i, args[i]));
        }
    }
}
