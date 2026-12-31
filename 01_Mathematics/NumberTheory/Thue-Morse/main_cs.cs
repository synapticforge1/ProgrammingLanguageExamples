// Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC program: prints the sequence at every step (7 lines), and no Console.ReadLine.
using System;
using System.Text;

namespace ThueMorse
{
    class Program
    {
        static void Main(string[] args)
        {
            Sequence(6);
        }

        public static void Sequence(int steps)
        {
            var sb1 = new StringBuilder("0");
            var sb2 = new StringBuilder("1");
            Console.WriteLine(sb1);
            for (int i = 0; i < steps; i++)
            {
                var tmp = sb1.ToString();
                sb1.Append(sb2);
                sb2.Append(tmp);
                Console.WriteLine(sb1);
            }
        }
    }
}
