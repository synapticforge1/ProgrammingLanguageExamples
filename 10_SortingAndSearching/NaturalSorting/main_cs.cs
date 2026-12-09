// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Transliterated from main_py.py (rewritten for the shared test data; not derived from the Rosetta Code C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Text;
using System.Text.RegularExpressions;

string[] ACC = { "À", "A", "Á", "A", "Â", "A", "Ã", "A", "Ä", "A", "Å", "A", "Ç", "C", "È", "E", "É", "E", "Ê", "E", "Ë", "E", "Ì", "I", "Í", "I", "Î", "I", "Ï", "I", "Ñ", "N", "Ò", "O", "Ó", "O", "Ô", "O", "Õ", "O", "Ö", "O", "Ø", "O", "Ù", "U", "Ú", "U", "Û", "U", "Ü", "U", "Ý", "Y", "Ÿ", "Y", "à", "a", "á", "a", "â", "a", "ã", "a", "ä", "a", "å", "a", "ç", "c", "è", "e", "é", "e", "ê", "e", "ë", "e", "ì", "i", "í", "i", "î", "i", "ï", "i", "ñ", "n", "ò", "o", "ó", "o", "ô", "o", "õ", "o", "ö", "o", "ø", "o", "ù", "u", "ú", "u", "û", "u", "ü", "u", "ý", "y", "ÿ", "y" };
string[] LIG = { "Æ", "AE", "Ĳ", "IJ", "Œ", "OE", "æ", "ae", "ĳ", "ij", "œ", "oe" };
string[] MISC = { "ß", "ss", "ſ", "s", "ʒ", "s" };

static string ReplacePairs(string s, string[] p)
{
    for (int i = 0; i < p.Length; i += 2) s = s.Replace(p[i], p[i + 1]);
    return s;
}

static string Display(string s) =>
    s.Replace("\t", "\\t").Replace("\n", "\\n").Replace("\u000b", "\\u000b").Replace("\u000c", "\\u000c").Replace("\r", "\\r");

var lists = new (string[] Data, Func<string, string> Sel)[]
{
    (new[] { "ignore leading spaces: 2-2", " ignore leading spaces: 2-1", "  ignore leading spaces: 2+0", "   ignore leading spaces: 2+1" }, s => s.TrimStart(' ')),
    (new[] { "ignore m.a.s spaces: 2-2", "ignore m.a.s  spaces: 2-1", "ignore m.a.s   spaces: 2+0", "ignore m.a.s    spaces: 2+1" }, s => Regex.Replace(s, " {2,}", " ")),
    (new[] { "Equiv. spaces: 3-3", "Equiv.\rspaces: 3-2", "Equiv.\fspaces: 3-1", "Equiv.\vspaces: 3+0", "Equiv.\nspaces: 3+1", "Equiv.\tspaces: 3+2" }, s => Regex.Replace(s, @"\s", " ")),
    (new[] { "cASE INDEPENENT: 3-2", "caSE INDEPENENT: 3-1", "casE INDEPENENT: 3+0", "case INDEPENENT: 3+1" }, s => s.ToLowerInvariant()),
    (new[] { "foo100bar99baz0.txt", "foo100bar10baz0.txt", "foo1000bar99baz10.txt", "foo1000bar99baz9.txt" }, s => Regex.Replace(s, @"\d+", m => m.Value.PadLeft(20, '0'))),
    (new[] { "The Wind in the Willows", "The 40th step more", "The 39 steps", "Wanda" }, s =>
    {
        var l = s.ToLowerInvariant();
        foreach (var p in new[] { "the ", "an ", "a " }) if (l.StartsWith(p)) return s.Substring(p.Length);
        return s;
    }),
    (new[] { "Equiv. ý accents: 2-2", "Equiv. Ý accents: 2-1", "Equiv. y accents: 2+0", "Equiv. Y accents: 2+1" }, s => ReplacePairs(s, ACC).ToLowerInvariant()),
    (new[] { "Ĳ ligatured ij", "no ligature" }, s => ReplacePairs(s, LIG)),
    (new[] { "Start with an ʒ: 2-2", "Start with an ſ: 2-1", "Start with an ß: 2+0", "Start with an s: 2+1" }, s => ReplacePairs(s, MISC)),
};

var stdout = new StreamWriter(Console.OpenStandardOutput(), new UTF8Encoding(false)) { NewLine = "\n" };
stdout.WriteLine("The 9 string lists, sorted 'naturally':\n");
for (int i = 0; i < lists.Length; i++)
{
    if (i > 0) stdout.WriteLine();
    foreach (var s in lists[i].Data.OrderBy(lists[i].Sel, StringComparer.Ordinal))
        stdout.WriteLine("'" + (i == 2 ? Display(s) : s) + "'");
}
stdout.Flush();
