// Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Text;

string[] testInputs = new string[] { "broood", "bananaaa", "hiphophiphop" };
foreach (string s in testInputs)
{
    int[] encoding = MoveToFront.Encode(s);
    string decoded = MoveToFront.Decode(encoding);
    Console.WriteLine($"{("'" + s + "'"),14} encodes to [{string.Join(", ", encoding)}], decodes back to '{decoded}'");
    if (decoded != s) throw new Exception("Whoops!");
}

static class MoveToFront
{
    private static char[] symbolTable;

    private static void setSymbolTable()
    {
        symbolTable = "abcdefghijklmnopqrstuvwxyz".ToCharArray();
    }

    private static void moveToFront(int charIndex)
    {
        char toFront = symbolTable[charIndex];
        for (int j = charIndex; j > 0; j--)
        {
            symbolTable[j] = symbolTable[j - 1];
        }
        symbolTable[0] = toFront;
    }

    public static int[] Encode(string input)
    {
        setSymbolTable();
        var output = new List<int>();
        foreach (char c in input)
        {
            for (int i = 0; i < 26; i++)
            {
                if (symbolTable[i] == c)
                {
                    output.Add(i);
                    moveToFront(i);
                    break;
                }
            }
        }
        return output.ToArray();
    }

    public static string Decode(int[] input)
    {
        setSymbolTable();
        var output = new StringBuilder(input.Length);
        foreach (int n in input)
        {
            output.Append(symbolTable[n]);
            moveToFront(n);
        }
        return output.ToString();
    }
}
