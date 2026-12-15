// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (one string, both results). See ATTRIBUTION.md.
using System;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

string test = "\ba\0b\n\rc\fdÃ";
Console.WriteLine(StripControlChars(test));
Console.WriteLine(StripExtended(test));

static string StripControlChars(string arg)
{
    char[] arrForm = arg.ToCharArray();
    StringBuilder buffer = new StringBuilder(arg.Length);//This many chars at most

    foreach(char ch in arrForm)
        if (!Char.IsControl(ch)) buffer.Append(ch);//Only add to buffer if not a control char

    return buffer.ToString();
}

static string StripExtended(string arg)
{
    StringBuilder buffer = new StringBuilder(arg.Length); //Max length
    foreach(char ch in arg)
    {
        UInt16 num = Convert.ToUInt16(ch);//In .NET, chars are UTF-16
        //The basic characters have the same code points as ASCII, and the extended characters are bigger
        if((num >= 32u) && (num <= 126u)) buffer.Append(ch);
    }
    return buffer.ToString();
}
