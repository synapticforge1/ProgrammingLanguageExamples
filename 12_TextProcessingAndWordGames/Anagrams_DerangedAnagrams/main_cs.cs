// Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
// Transliterated from main_go.go (Rosetta Code's C# section has no standalone program for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
static bool Deranged(string a, string b)
{
    if (a.Length != b.Length) return false;
    for (int i = 0; i < a.Length; i++)
        if (a[i] == b[i]) return false;
    return true;
}

var words = File.ReadAllText("rsc/unixdict.txt").Split('\n');

var m = new Dictionary<string, List<string>>();
int bestLen = 0;
string w1 = "", w2 = "";

foreach (var w in words)
{
    // don't bother: too short to beat current record
    if (w.Length <= bestLen) continue;

    // save strings in map, with sorted string as key
    var letters = w.ToCharArray();
    Array.Sort(letters);
    var k = new string(letters);

    if (!m.TryGetValue(k, out var group))
    {
        m[k] = new List<string> { w };
        continue;
    }

    foreach (var c in group)
    {
        if (Deranged(w, c))
        {
            bestLen = w.Length;
            w1 = c;
            w2 = w;
            break;
        }
    }

    group.Add(w);
}

Console.WriteLine($"{w1} {w2}");
