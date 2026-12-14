// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Linq;

namespace CaesarCypher
{
    class Program
    {
        static char Encrypt(char ch, int code)
        {
            if (!char.IsLetter(ch)) return ch;

            char offset = char.IsUpper(ch) ? 'A' : 'a';
            return (char)((ch + code - offset) % 26 + offset);
        }

        static string Encrypt(string input, int code)
        {
            return new string(input.Select(ch => Encrypt(ch, code)).ToArray());
        }

        static string Decrypt(string input, int code)
        {
            return Encrypt(input, 26 - code);
        }

        const string TestCase = "The quick brown fox jumped over the lazy dogs";

        static void Main()
        {
            // The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
            Console.WriteLine(Encrypt("HI", 2));
            Console.WriteLine(Encrypt("HI", 20));

            string str = TestCase;

            Console.WriteLine(str);
            str = Encrypt(str, 11);
            Console.WriteLine(str);
            str = Decrypt(str, 11);
            Console.WriteLine(str);
        }
    }
}
