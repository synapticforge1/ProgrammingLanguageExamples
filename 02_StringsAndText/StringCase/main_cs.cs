// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Linq;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

string input = "alphaBETA";
Console.WriteLine(input.ToUpper());
Console.WriteLine(input.ToLower());
Console.WriteLine(StringCase(input));
Console.WriteLine(Capitalize("fOo bAR"));
Console.WriteLine(Title("fOo bAR"));
Console.WriteLine(CapWords("fOo bAR"));
Console.WriteLine(Title("foo's bar"));
Console.WriteLine(CapWords("foo's bar"));

// swaps the case of every letter
static string StringCase(string str)
{
    string newStr = "";
    foreach (char i in str.ToCharArray())
        if (char.IsLower(i))
            newStr += char.ToUpper(i);
        else
            newStr += char.ToLower(i);
    return newStr;
}

static string Capitalize(string s) =>
    s.Length == 0 ? s : char.ToUpper(s[0]) + s.Substring(1).ToLower();

// like Python's str.title(): a letter after a non-letter starts a word
static string Title(string s)
{
    var sb = new StringBuilder();
    bool prevAlpha = false;
    foreach (char c in s)
    {
        bool a = char.IsLetter(c);
        sb.Append(a ? (prevAlpha ? char.ToLower(c) : char.ToUpper(c)) : c);
        prevAlpha = a;
    }
    return sb.ToString();
}

// like Python's string.capwords(): capitalize each space-separated word
static string CapWords(string s) => string.Join(" ", s.Split(' ').Select(Capitalize));
