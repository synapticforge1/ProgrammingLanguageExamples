// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

static IEnumerable<string> Multisplit(string s, params string[] delimiters)
{
    var currentString = new StringBuilder(); // the text since the last separator

    int index = 0; // current position in the string

    while (index < s.Length)
    {
        // highest priority separator found at the current index, or -1 if there is none
        int found = Array.FindIndex(delimiters, delimiter =>
            s.Length >= index + delimiter.Length &&
            s.Substring(index, delimiter.Length) == delimiter);

        if (found >= 0)
        {
            if (currentString.Length > 0)
                yield return "'" + currentString.ToString() + "'";
            yield return string.Format("({0}, {1})", found, index);
            currentString.Clear();
            index += delimiters[found].Length;
        }
        else
        {
            currentString.Append(s[index++]);
        }
    }

    if (currentString.Length > 0)
        yield return "'" + currentString.ToString() + "'"; // anything left over
}

Console.WriteLine("[" + string.Join(", ", Multisplit("a!===b=!=c", "==", "!=", "=")) + "]");
Console.WriteLine("[" + string.Join(", ", Multisplit("a!===b=!=c", "!=", "==", "=")) + "]");
