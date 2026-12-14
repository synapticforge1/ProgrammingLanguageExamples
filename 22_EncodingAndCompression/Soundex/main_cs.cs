// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;

var testWords = new (string Word, string Expected)[]
{
    ("Ashcraft", "A261"), ("Ashcroft", "A261"), ("Gauss", "G200"), ("Ghosh", "G200"),
    ("Hilbert", "H416"), ("Heilbronn", "H416"), ("Lee", "L000"), ("Lloyd", "L300"),
    ("Moses", "M220"), ("Pfister", "P236"), ("Robert", "R163"), ("Rupert", "R163"),
    ("Rubin", "R150"), ("Tymczak", "T522"), ("Soundex", "S532"), ("Example", "E251")
};

foreach (var (word, expected) in testWords)
    Console.WriteLine("{0} -> {1} -> {2}", word.PadRight(9), expected, (Soundex(word) == expected) ? "true" : "false");

static string Soundex(string word)
{
    const string soundexAlphabet = "0123012#02245501262301#202";
    string soundexString = "";
    char lastSoundexChar = '?';
    word = word.ToUpper();

    foreach (var c in from ch in word
                      where ch >= 'A' &&
                            ch <= 'Z' &&
                            soundexString.Length < 4
                      select ch)
    {
        char thisSoundexChar = soundexAlphabet[c - 'A'];

        if (soundexString.Length == 0)
            soundexString += c;
        else if (thisSoundexChar == '#')
            continue;
        else if (thisSoundexChar != '0' &&
                 thisSoundexChar != lastSoundexChar)
            soundexString += thisSoundexChar;

        lastSoundexChar = thisSoundexChar;
    }

    return soundexString.PadRight(4, '0');
}
