// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static List<string> Toks(string s) =>
    s.Contains(' ') ? s.Split(' ', StringSplitOptions.RemoveEmptyEntries).ToList()
                    : s.Select(c => c.ToString()).ToList();

static void OrderDisjoint(List<string> data, List<string> items)
{
    var used = new bool[data.Count];
    var idx = new List<int>();
    foreach (var it in items)
    {
        for (int j = 0; j < data.Count; j++)
        {
            if (!used[j] && data[j] == it) { used[j] = true; idx.Add(j); break; }
        }
    }
    idx.Sort();
    for (int i = 0; i < idx.Count; i++) data[idx[i]] = items[i];
}

var cases = new (string, string)[]
{
    ("the cat sat on the mat", "mat cat"), ("the cat sat on the mat", "cat mat"),
    ("ABCABCABC", "CACA"), ("ABCABDABE", "EADA"), ("AB", "B"), ("AB", "BA"), ("ABBA", "BA"),
    ("", ""), ("A", "A"), ("AB", ""), ("ABBA", "AB"), ("ABAB", "AB"), ("ABAB", "BABA"),
    ("ABCCBA", "ACAC"), ("ABCCBA", "CACA"),
};
foreach (var (ds, iss) in cases)
{
    var d = Toks(ds);
    var it = Toks(iss);
    var a = ("'" + string.Join(" ", d) + "'").PadRight(24);
    var b = ("'" + string.Join(" ", it) + "'").PadRight(9);
    OrderDisjoint(d, it);
    Console.WriteLine($"Data M: {a} Order N: {b} -> M' '{string.Join(" ", d)}'");
}
