// Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;

string trString(string oldString, char[int][char] repDict)
{
    int[char] seen;
    string newChars;
    foreach (char c; oldString)
    {
        int i = seen.get(c, 0) + 1;
        seen[c] = i;
        char r = c;
        if (auto inner = c in repDict)
            if (auto p = i in *inner)
                r = *p;
        newChars ~= r;
    }
    return newChars;
}

void main()
{
    char[int][char] rep = [
        'a': [1: 'A', 2: 'B', 4: 'C', 5: 'D'],
        'b': [1: 'E'],
        'r': [2: 'F'],
    ];
    writeln("abracadabra -> ", trString("abracadabra", rep));
}
