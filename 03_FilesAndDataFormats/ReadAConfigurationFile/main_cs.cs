// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

// A list of pairs keeps insertion order, like the Python dict.
var map = new List<KeyValuePair<string, string>> { new("Needs Peeling", "true") };
void Put(string key, string value)
{
    int i = map.FindIndex(p => p.Key == key);
    if (i >= 0) map[i] = new(key, value); else map.Add(new(key, value));
}

foreach (var raw in File.ReadAllLines("rsc/rosetta.conf"))
{
    var line = raw.Trim();
    if (line.Length == 0 || line.StartsWith('#') || line.StartsWith(';')) continue;

    int space = line.IndexOf(' ');
    string key = space < 0 ? line : line[..space];
    string value = space < 0 ? "" : line[(space + 1)..];
    switch (key)
    {
        case "FULLNAME": Put("Full Name", value); break;
        case "FAVOURITEFRUIT": Put("Favorite Fruit", value); break;
        case "NEEDSPEELING": Put("Needs Peeling", value); break;
        case "SEEDSREMOVED": Put("Seeds Removed", value); break;
        case "OTHERFAMILY":
            Put("Other Family", "[" + string.Join(", ", value.Split(',').Select(s => "'" + s.Trim() + "'")) + "]");
            break;
        default: Console.WriteLine($"Encountered unexpected key {key}={value}"); break;
    }
}

foreach (var (key, value) in map)
{
    Console.WriteLine($"{key}:");
    Console.WriteLine(value);
    Console.WriteLine();
}
