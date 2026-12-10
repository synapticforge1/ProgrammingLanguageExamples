// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_py.py.
using System;
using System.Security.Cryptography;
using System.Text;

static long Mine(string text, string difficulty, long startNonce, long stepBy, long limit)
{
    long nonce = startNonce;
    while (nonce < limit)
    {
        // Create the input string: "Rosetta code" + nonce
        string input = $"{text}{nonce}";

        // Double SHA-256: the second hash is of the raw bytes of the first
        byte[] firstPass = SHA256.HashData(Encoding.UTF8.GetBytes(input));
        string finalHash = Convert.ToHexStringLower(SHA256.HashData(firstPass));

        if (finalHash.StartsWith(difficulty, StringComparison.Ordinal))
        {
            return nonce;
        }

        nonce += stepBy;
    }
    return -1;
}

string text = "Rosetta code";
string difficulty = "000000";
long rangeLimit = 13000000;

// PASS 1: EVEN
Console.WriteLine("Starting PASS 1: Even numbers only...");
long result = Mine(text, difficulty, 0, 2, rangeLimit);
if (result >= 0)
{
    Console.WriteLine($"Success! Found in Even Pass. Nonce: {result}");
    return;
}

// PASS 2: ODD
Console.WriteLine("Even Pass failed. Starting PASS 2: Odd numbers only...");
result = Mine(text, difficulty, 1, 2, rangeLimit);
if (result >= 0)
{
    Console.WriteLine($"Success! Found in Odd Pass. Nonce: {result}");
    return;
}

Console.WriteLine($"No hash found within the range 0-{rangeLimit}");
