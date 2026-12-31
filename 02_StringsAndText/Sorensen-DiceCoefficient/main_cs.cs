// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

// convert a phrase into a count of bigram tokens of its words
static Dictionary<string, int> Tokenizetext(string txt)
{
    var tokens = new Dictionary<string, int>();
    foreach (var wrd in txt.ToLowerInvariant().Split(' '))
    {
        var r = wrd.EnumerateRunes().Select(x => x.ToString()).ToArray();
        if (r.Length == 1)
        {
            tokens[wrd] = tokens.GetValueOrDefault(wrd) + 1;
        }
        else
        {
            for (int i = 0; i + 1 < r.Length; i++)
            {
                var k = r[i] + r[i + 1];
                tokens[k] = tokens.GetValueOrDefault(k) + 1;
            }
        }
    }
    return tokens;
}

// Sorenson-Dice similarity of multisets
static double SorensonDice(string text1, string text2)
{
    var bc1 = Tokenizetext(text1);
    var bc2 = Tokenizetext(text2);
    int inter = 0;
    foreach (var (k, n) in bc1) inter += Math.Min(n, bc2.GetValueOrDefault(k));
    return 2.0 * inter / (bc1.Values.Sum() + bc2.Values.Sum());
}

var alltasks = File.ReadAllText("rsc/tasklist_sorenson.txt", Encoding.UTF8).Split('\n');
var sb = new StringBuilder();
foreach (var testtext in new[] { "Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers" })
{
    // value descending, ties by task text descending (ordinal)
    var taskvalues = alltasks.Select(t => (Val: SorensonDice(testtext, t), Task: t)).ToList();
    taskvalues.Sort((a, b) =>
    {
        int c = b.Val.CompareTo(a.Val);
        return c != 0 ? c : string.CompareOrdinal(b.Task, a.Task);
    });
    sb.Append('\n').Append(testtext).Append(":\n");
    foreach (var (val, task) in taskvalues.Take(5))
        sb.Append("  ").Append(val.ToString("F6", System.Globalization.CultureInfo.InvariantCulture)).Append("  ").Append(task).Append('\n');
}
Console.Out.Write(sb.ToString());
