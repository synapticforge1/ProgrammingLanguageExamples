// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (the delimiter is a regex character class). See ATTRIBUTION.md.
using System;
using System.Text.RegularExpressions;

string RemoveComments(string str, string delimiter)
{
    //regular expression to find a character (delimiter) and
    //      replace it and everything following it with an empty string.
    //.Trim() will remove all beginning and ending white space.
    return Regex.Replace(str, delimiter + ".+", string.Empty).Trim();
}

Console.WriteLine(RemoveComments("apples ; pears # and bananas", "[;#]"));
Console.WriteLine(RemoveComments("apples ; pears # and bananas", "!"));
