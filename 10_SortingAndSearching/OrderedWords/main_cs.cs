// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static bool IsOrdered(string w)
{
    for (int i = 1; i < w.Length; i++)
        if (w[i - 1] > w[i]) return false;
    return true;
}

var path = Path.Combine("rsc", "unixdict.txt");
if (!File.Exists(path))
{
    Console.WriteLine("Error: Could not find the file at rsc/unixdict.txt");
    return;
}
int maxLen = 0;
var res = new List<string>();
foreach (var w in File.ReadAllText(path).Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries))
{
    if (!IsOrdered(w)) continue;
    if (w.Length > maxLen) { maxLen = w.Length; res.Clear(); }
    if (w.Length == maxLen) res.Add(w);
}
Console.WriteLine(string.Join("\n", res));
