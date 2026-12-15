// Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Collections.Generic;
using System.Text;

static string TrString(string oldString, Dictionary<char, Dictionary<int, char>> repDict)
{
    var seen = new Dictionary<char, int>();
    var newChars = new StringBuilder();
    foreach (char c in oldString)
    {
        int i = (seen.TryGetValue(c, out int n) ? n : 0) + 1;
        seen[c] = i;
        if (repDict.TryGetValue(c, out var inner) && inner.TryGetValue(i, out char r))
            newChars.Append(r);
        else
            newChars.Append(c);
    }
    return newChars.ToString();
}

var rep = new Dictionary<char, Dictionary<int, char>>
{
    ['a'] = new() { [1] = 'A', [2] = 'B', [4] = 'C', [5] = 'D' },
    ['b'] = new() { [1] = 'E' },
    ['r'] = new() { [2] = 'F' },
};
System.Console.WriteLine("abracadabra -> " + TrString("abracadabra", rep));
