// Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
// Transliterated from main_go.go (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Text;

// J = I, the task's example.
var pf = new Playfair("Playfair example", PlayfairOption.IEqualsJ);
pf.PrintTable();
string encoded = pf.Encode("Hide the gold in...the TREESTUMP!!!");
Console.WriteLine("\nEncoded text is : " + encoded);
Console.WriteLine("Decoded text is : " + pf.Decode(encoded));

enum PlayfairOption { NoQ, IEqualsJ }

class Playfair
{
    readonly PlayfairOption pfo;
    readonly char[,] table = new char[5, 5];

    public Playfair(string keyword, PlayfairOption pfo)
    {
        this.pfo = pfo;
        // Build table.
        var used = new bool[26];
        if (pfo == PlayfairOption.NoQ) used[16] = true; // Q used
        else used[9] = true; // J used
        string alphabet = keyword.ToUpperInvariant() + "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
        int i = 0, j = 0;
        foreach (char c in alphabet)
        {
            if (c < 'A' || c > 'Z') continue;
            int d = c - 65;
            if (!used[d])
            {
                table[i, j] = c;
                used[d] = true;
                j++;
                if (j == 5)
                {
                    i++;
                    if (i == 5) break; // table has been filled
                    j = 0;
                }
            }
        }
    }

    string GetCleanText(string plainText)
    {
        var clean = new StringBuilder();
        char prev = '\0';
        foreach (char raw in plainText.ToUpperInvariant())
        {
            char next = raw;
            if (next < 'A' || next > 'Z' || (next == 'Q' && pfo == PlayfairOption.NoQ)) continue;
            if (next == 'J' && pfo == PlayfairOption.IEqualsJ) next = 'I';
            if (next == prev) clean.Append('X');
            clean.Append(next);
            prev = next;
        }
        if (clean.Length % 2 == 1)
        {
            // Dangling letter at end so add another letter to complete digram.
            clean.Append(clean[clean.Length - 1] != 'X' ? 'X' : 'Z');
        }
        return clean.ToString();
    }

    (int, int) FindChar(char c)
    {
        for (int i = 0; i < 5; i++)
            for (int j = 0; j < 5; j++)
                if (table[i, j] == c) return (i, j);
        return (-1, -1);
    }

    public string Encode(string plainText)
    {
        string clean = GetCleanText(plainText);
        var cipher = new StringBuilder();
        int l = clean.Length;
        for (int i = 0; i < l; i += 2)
        {
            var (row1, col1) = FindChar(clean[i]);
            var (row2, col2) = FindChar(clean[i + 1]);
            if (row1 == row2)
            {
                cipher.Append(table[row1, (col1 + 1) % 5]);
                cipher.Append(table[row2, (col2 + 1) % 5]);
            }
            else if (col1 == col2)
            {
                cipher.Append(table[(row1 + 1) % 5, col1]);
                cipher.Append(table[(row2 + 1) % 5, col2]);
            }
            else
            {
                cipher.Append(table[row1, col2]);
                cipher.Append(table[row2, col1]);
            }
            if (i < l - 2) cipher.Append(' ');
        }
        return cipher.ToString();
    }

    public string Decode(string cipherText)
    {
        var decoded = new StringBuilder();
        int l = cipherText.Length;
        // cipherText will include spaces so we need to skip them.
        for (int i = 0; i < l; i += 3)
        {
            var (row1, col1) = FindChar(cipherText[i]);
            var (row2, col2) = FindChar(cipherText[i + 1]);
            if (row1 == row2)
            {
                decoded.Append(table[row1, (col1 + 4) % 5]);
                decoded.Append(table[row2, (col2 + 4) % 5]);
            }
            else if (col1 == col2)
            {
                decoded.Append(table[(row1 + 4) % 5, col1]);
                decoded.Append(table[(row2 + 4) % 5, col2]);
            }
            else
            {
                decoded.Append(table[row1, col2]);
                decoded.Append(table[row2, col1]);
            }
            if (i < l - 3) decoded.Append(' ');
        }
        return decoded.ToString();
    }

    public void PrintTable()
    {
        Console.WriteLine("The table to be used is :\n");
        for (int i = 0; i < 5; i++)
        {
            for (int j = 0; j < 5; j++)
            {
                if (j > 0) Console.Write(' ');
                Console.Write(table[i, j]);
            }
            Console.WriteLine();
        }
    }
}
