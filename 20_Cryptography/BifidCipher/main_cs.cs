// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);
string text = "The invasion will start on the first of January";

Bifid bifid1 = new Bifid(5, "ABCDEFGHIKLMNOPQRSTUVWXYZ");
Bifid bifid2 = new Bifid(5, "BGWKZQPNDSIOAXEFCLUMTHYVR");
Bifid bifid3 = new Bifid(5, "PLAYFIREXMBCDGHKNOQSTUVWZ");
Bifid bifid4 = new Bifid(6, "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789");

RunTest(bifid1, "ATTACKATDAWN");
RunTest(bifid2, "FLEEATONCE");
RunTest(bifid1, "FLEEATONCE");
RunTest(bifid3, text.ToUpper().Replace("J", "I"));
RunTest(bifid4, text.ToUpper());

static void RunTest(Bifid bifid, string message)
{
    bifid.Display();
    Console.WriteLine("Message  : " + message);
    string encrypted = bifid.Encrypt(message);
    Console.WriteLine("Encrypted: " + encrypted);
    string decrypted = bifid.Decrypt(encrypted);
    Console.WriteLine("Decrypted: " + decrypted);
    Console.WriteLine();
}

public class Bifid
{
    private char[,] grid;
    private int n;
    private Dictionary<char, Point> coordinates = new Dictionary<char, Point>();

    public Bifid(int n, string text)
    {
        if (text.Length != n * n)
        {
            throw new ArgumentException("Incorrect length of text");
        }

        this.n = n;
        grid = new char[n, n];
        int row = 0;
        int col = 0;

        foreach (char ch in text)
        {
            grid[row, col] = ch;
            coordinates[ch] = new Point(row, col);
            col += 1;
            if (col == n)
            {
                col = 0;
                row += 1;
            }
        }

        if (n == 5)
        {
            coordinates['J'] = coordinates['I'];
        }
    }

    // Letters that are not in the square (spaces) are ignored.
    public string Encrypt(string text)
    {
        List<int> rowOne = new List<int>();
        List<int> rowTwo = new List<int>();

        foreach (char ch in text)
        {
            if (coordinates.TryGetValue(ch, out Point coordinate))
            {
                rowOne.Add(coordinate.X);
                rowTwo.Add(coordinate.Y);
            }
        }

        rowOne.AddRange(rowTwo);
        var result = new StringBuilder();

        for (int i = 0; i < rowOne.Count - 1; i += 2)
        {
            result.Append(grid[rowOne[i], rowOne[i + 1]]);
        }

        return result.ToString();
    }

    public string Decrypt(string text)
    {
        List<int> row = new List<int>();

        foreach (char ch in text)
        {
            if (coordinates.TryGetValue(ch, out Point coordinate))
            {
                row.Add(coordinate.X);
                row.Add(coordinate.Y);
            }
        }

        int middle = row.Count / 2;
        List<int> rowOne = row.GetRange(0, middle);
        List<int> rowTwo = row.GetRange(middle, row.Count - middle);
        var result = new StringBuilder();

        for (int i = 0; i < middle; i++)
        {
            result.Append(grid[rowOne[i], rowTwo[i]]);
        }

        return result.ToString();
    }

    // Prints the square the way Python's pprint prints a tuple of tuples.
    public void Display()
    {
        for (int r = 0; r < n; r++)
        {
            var parts = new List<string>();
            for (int c = 0; c < n; c++)
            {
                parts.Add("'" + grid[r, c] + "'");
            }
            Console.WriteLine((r == 0 ? "((" : " (") + string.Join(", ", parts) + (r == n - 1 ? "))" : "),"));
        }
    }
}
