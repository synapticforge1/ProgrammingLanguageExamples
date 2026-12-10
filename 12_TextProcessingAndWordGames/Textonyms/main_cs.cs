// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const string LocalPath = "rsc/unixdict.txt";

static char Digit(char c) => c switch
{
    'a' or 'b' or 'c' => '2',
    'd' or 'e' or 'f' => '3',
    'g' or 'h' or 'i' => '4',
    'j' or 'k' or 'l' => '5',
    'm' or 'n' or 'o' => '6',
    'p' or 'q' or 'r' or 's' => '7',
    't' or 'u' or 'v' => '8',
    'w' or 'x' or 'y' or 'z' => '9',
    _ => '\0',
};

// digit text of a word, or null when it has a character outside a-z
static string? ToNum(string w)
{
    var sb = new System.Text.StringBuilder();
    foreach (var c in w)
    {
        var d = Digit(c);
        if (d == '\0') return null;
        sb.Append(d);
    }
    return sb.ToString();
}

if (!File.Exists(LocalPath))
{
    Console.WriteLine($"Error: The file '{LocalPath}' was not found.");
    return;
}
var words = File.ReadAllText(LocalPath).ToLowerInvariant().Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
var wordSet = new HashSet<string>(words);
var num2words = new Dictionary<string, List<string>>();
int reject = 0;
foreach (var word in words)
{
    var num = ToNum(word);
    if (num == null) { reject++; continue; }
    if (!num2words.TryGetValue(num, out var list)) num2words[num] = list = new List<string>();
    list.Add(word);
}
int moreThanOne = num2words.Values.Count(v => v.Count > 1);
int maxPerNum = num2words.Values.Max(v => v.Count);

Console.WriteLine($"Read {words.Length} words from '{LocalPath}'");
Console.WriteLine($"\nThere are {words.Length - reject} words in {LocalPath} which can be represented by the Textonyms mapping.");
Console.WriteLine($"They require {num2words.Count} digit combinations to represent them.");
Console.WriteLine($"{moreThanOne} digit combinations represent Textonyms.");
Console.WriteLine($"\nThe numbers mapping to the most words map to {maxPerNum} words each:");
var most = num2words.Where(kv => kv.Value.Count == maxPerNum).Select(kv => kv.Key).ToList();
most.Sort(string.CompareOrdinal);
foreach (var k in most)
    Console.WriteLine($"  {k} maps to: {string.Join(", ", num2words[k])}");

// Interactive conversions: fixed moves instead of stdin, so the output is deterministic
foreach (var move in new[] { "269", "paw", "home", "12", "9999999999", "" })
{
    Console.WriteLine($"\nType a number or a word to get the translation and textonyms: {move}");
    var inp = move.Trim().ToLowerInvariant();
    if (inp.Length == 0)
    {
        Console.WriteLine("Thank you");
        break;
    }
    if (inp.All(c => c >= '2' && c <= '9'))
    {
        if (num2words.TryGetValue(inp, out var w))
            Console.WriteLine($"  Number {inp} has the following textonyms in the dictionary: {string.Join(", ", w)}");
        else
            Console.WriteLine($"  Number {inp} has no textonyms in the dictionary.");
    }
    else if (ToNum(inp) is string num)
    {
        num2words.TryGetValue(num, out var w);
        Console.WriteLine($"  Word {inp} is{(wordSet.Contains(inp) ? "" : "n't")} in the dictionary and is number {num} with textonyms: {string.Join(", ", w ?? new List<string>())}");
    }
    else
        Console.WriteLine($"  I don't understand '{inp}'");
}
