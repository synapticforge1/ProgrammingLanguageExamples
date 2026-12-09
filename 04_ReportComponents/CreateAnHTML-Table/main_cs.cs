// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Linq;

// One fixed table of numbers (rows 1-5, columns X, Y, Z) instead of random values.
int[][] data = {
    new[] { 4821, 7305, 1962 }, new[] { 9140, 2577, 6038 }, new[] { 3316, 8891, 5724 },
    new[] { 7059, 1483, 9276 }, new[] { 2648, 6512, 3897 },
};

static string Tag(string name, string txt, string attr = "") => $"<{name}{attr}>{txt}</{name}>";

var header = Tag("tr", string.Concat(",X,Y,Z".Split(',').Select(t => Tag("th", t)))) + "\n";
var rows = string.Join("\n", Enumerable.Range(1, 5).Select(i =>
    Tag("tr", Tag("td", i.ToString(), " style=\"font-weight: bold;\"") +
        string.Concat(data[i - 1].Select(v => Tag("td", v.ToString()))))));
Console.WriteLine(Tag("table", "\n" + header + rows + "\n"));
