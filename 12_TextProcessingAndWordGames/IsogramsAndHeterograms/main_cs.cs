// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Returns n when every character of the word is used exactly n times, else 0
static int IsogramLevel(string word)
{
    var counts = new Dictionary<char, int>();
    foreach (char c in word.ToLowerInvariant())
        counts[c] = counts.GetValueOrDefault(c) + 1;
    if (counts.Count == 0) return 0;
    int n = counts.Values.First();
    return counts.Values.All(v => v == n) ? n : 0;
}

static string PyList(IEnumerable<string> v) => "[" + string.Join(", ", v.Select(w => "'" + w + "'")) + "]";

var path = Path.Combine("rsc", "unixdict.txt");
if (!File.Exists(path))
{
    Console.WriteLine("Error: Could not find the file at rsc/unixdict.txt");
    return;
}

var isograms = new SortedDictionary<int, List<string>>();
foreach (var line in File.ReadAllLines(path))
{
    var word = line.Trim();
    int n = IsogramLevel(word);
    if (n > 0)
    {
        if (!isograms.ContainsKey(n)) isograms[n] = new List<string>();
        isograms[n].Add(word);
    }
}

// Longest first, then alphabetical
foreach (var list in isograms.Values)
    list.Sort((a, b) => a.Length != b.Length ? b.Length.CompareTo(a.Length) : string.CompareOrdinal(a, b));

foreach (var k in isograms.Keys.Reverse())
    if (k > 1)
        Console.WriteLine($"({isograms[k].Count}) {k}-isograms: {PyList(isograms[k])}");

const int minChars = 10;
var large = isograms.GetValueOrDefault(1, new List<string>()).Where(w => w.Length > minChars).ToList();
Console.WriteLine($"\n({large.Count}) heterograms with more than {minChars} chars:");
Console.WriteLine(PyList(large));
