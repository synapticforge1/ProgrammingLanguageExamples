// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
using System.Diagnostics;
using System.Globalization;
using System.Text;

const int MAXN = 7;
var inv = CultureInfo.InvariantCulture;

// All arrangements of the characters of s by position, in lexicographic index order (like itertools.permutations).
static List<string> Permutations(string s)
{
    var output = new List<string>();
    var used = new bool[s.Length];
    var cur = new StringBuilder();
    void Rec()
    {
        if (cur.Length == s.Length) { output.Add(cur.ToString()); return; }
        for (int i = 0; i < s.Length; i++)
        {
            if (used[i]) continue;
            used[i] = true;
            cur.Append(s[i]);
            Rec();
            cur.Length--;
            used[i] = false;
        }
    }
    Rec();
    return output;
}

static string AllChars(int n) => "ABCDEFGHIJKLMNOPQRSTUVWXYZ".Substring(0, n);

static void Check(string sp, List<string> allperms)
{
    foreach (var p in allperms)
        if (!sp.Contains(p, StringComparison.Ordinal)) throw new InvalidOperationException("Not every permutation is in the superpermutation");
}

// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
static string SPerm0(int n)
{
    var allperms = Permutations(AllChars(n));
    var sp = allperms[0];
    var tofind = new HashSet<string>(allperms.Skip(1));
    while (tofind.Count > 0)
    {
        bool done = false;
        for (int skip = 1; skip < n && !done; skip++)
        {
            var tail = sp.Substring(sp.Length - n).Substring(0, skip);
            foreach (var trialAdd in Permutations(tail))
            {
                var trialPerm = (sp + trialAdd).Substring(sp.Length + trialAdd.Length - n);
                if (tofind.Contains(trialPerm))
                {
                    sp += trialAdd;
                    tofind.Remove(trialPerm);
                    done = true;
                    break;
                }
            }
        }
        if (!done) throw new InvalidOperationException("no progress");
    }
    Check(sp, allperms);
    return sp;
}

// Concatenate all perms, last to first, if not already part of the concatenation.
static string SPerm1(int n)
{
    var allperms = Permutations(AllChars(n));
    allperms.Sort(StringComparer.Ordinal);
    var sp = new StringBuilder();
    for (int i = allperms.Count - 1; i >= 0; i--)
        if (!sp.ToString().Contains(allperms[i], StringComparison.Ordinal)) sp.Append(allperms[i]);
    Check(sp.ToString(), allperms);
    return sp.ToString();
}

// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
static string SPerm2(int n)
{
    var allperms = Permutations(AllChars(n));
    allperms.Sort(StringComparer.Ordinal);
    var sp = "";
    int lo = 0, hi = allperms.Count; // perms[lo, hi) remain
    while (lo < hi)
    {
        var a = allperms[lo++];
        if (!sp.Contains(a, StringComparison.Ordinal)) sp += a;
        if (lo < hi)
        {
            var b = allperms[--hi];
            if (!sp.Contains(b, StringComparison.Ordinal)) sp += b;
        }
    }
    Check(sp, allperms);
    return sp;
}

// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
static string SPerm3(int n, int sign)
{
    var allperms = Permutations(AllChars(n));
    allperms.Sort(StringComparer.Ordinal);
    var perms = new List<string>(allperms);
    var sp = "";
    while (perms.Count > 0)
    {
        var lastn = sp.Length < n ? sp : sp.Substring(sp.Length - n);
        int best = 0, bestVal = int.MinValue;
        for (int i = 0; i < perms.Count; i++)
        {
            var p = perms[i];
            int score = 0;
            for (int j = 0; j < p.Length && j < lastn.Length; j++)
                if (p[j] == lastn[j]) score++;
            if (sign * score > bestVal) { bestVal = sign * score; best = i; }
        }
        var nxt = perms[best];
        perms.RemoveAt(best);
        if (!sp.Contains(nxt, StringComparison.Ordinal)) sp += nxt;
    }
    Check(sp, allperms);
    return sp;
}

var algos = new (string Name, string Doc, Func<int, string> Func)[]
{
    ("s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", SPerm0),
    ("s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", SPerm1),
    ("s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", SPerm2),
    ("s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", n => SPerm3(n, 1)),
    ("s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", n => SPerm3(n, -1)),
};
var longest = new long[MAXN + 1];
long f = 1;
for (int n = 0; n <= MAXN; n++)
{
    if (n > 0) f *= n;
    longest[n] = f * n;
}

Console.Out.NewLine = "\n";
Console.Error.NewLine = "\n";
Console.WriteLine("Generate a short Superpermutation of n characters A... as a string using various algorithms.");
var weights = new List<(string Name, double Weight)>();
var runtimes = new List<(string Name, double Seconds)>();
foreach (var (name, doc, func) in algos)
{
    Console.WriteLine($"\n###\n### {name}\n###");
    Console.WriteLine($"\n{doc}\n");
    double weight = 1.0;
    var watch = new Stopwatch();
    for (int n = 1; n <= MAXN; n++)
    {
        watch.Start();
        int len = func(n).Length;
        watch.Stop();
        double r = (double)len / longest[n];
        double wt = r * r;
        Console.WriteLine($"  For N={n}: SP length {len,5} Max: {longest[n],5} Weight: {wt.ToString("F2", inv),5}");
        weight *= wt;
    }
    weight = 1.0 / Math.Pow(weight, 1.0 / MAXN);
    Console.WriteLine($"{"",29} Overall Weight: {weight.ToString("F2", inv),5}");
    weights.Add((name, weight));
    double seconds = watch.Elapsed.TotalSeconds;
    Console.Error.WriteLine($"  {name}: {seconds.ToString("F1", inv)} seconds");
    runtimes.Add((name, seconds));
}

Console.WriteLine("\n###\n### Algorithms ordered by shortest superpermutations first\n###");
foreach (var (name, w) in weights.OrderByDescending(x => x.Weight))
    Console.WriteLine($"{name,12} ({w.ToString("F3", inv)})");

Console.Error.WriteLine("\n###\n### Algorithms ordered by shortest runtime first\n###");
foreach (var (name, t) in runtimes.OrderBy(x => x.Seconds))
    Console.Error.WriteLine($"{name,12} ({t.ToString("F3", inv)})");
