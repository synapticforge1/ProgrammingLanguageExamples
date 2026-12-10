// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.IO;
using System.Text.RegularExpressions;

var rx = new Regex(@"\s+");
int count = 0, invalid = 0, allGood = 0;
var dateMap = new Dictionary<string, int>();
var order = new List<string>(); // dates in first-seen order

foreach (var line in File.ReadLines("rsc/readings.txt"))
{
    count++;
    var fields = rx.Split(line.Trim());
    var date = fields[0];
    if (fields.Length == 49)
    {
        if (!dateMap.ContainsKey(date)) { dateMap[date] = 0; order.Add(date); }
        dateMap[date]++;
        int good = 0;
        for (int i = 2; i < fields.Length; i += 2)
            if (int.Parse(fields[i]) >= 1) good++;
        if (good == 24) allGood++;
    }
    else
    {
        invalid++;
    }
}

Console.WriteLine("File = rsc/readings.txt");
Console.WriteLine("\nDuplicated dates:");
foreach (var d in order)
    if (dateMap[d] > 1) Console.WriteLine($"  {d} ({dateMap[d]} times)");
Console.WriteLine($"\nTotal number of records   : {count}");
Console.WriteLine($"Number of invalid records : {invalid} ({(double)invalid / count * 100.0:F2}%)");
Console.WriteLine($"Number which are all good : {allGood} ({(double)allGood / count * 100.0:F2}%)");
