// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Text.RegularExpressions;

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from scriptedInput instead of the keyboard, and the start word is fixed.
const string startWord = "boat";
string[] scriptedInput = { "alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty" };
int scriptPos = 0;

// Stand-in for Console.ReadLine(): print the prompt and the next scripted line.
string ReadScripted(string prompt)
{
    string line = scriptedInput[scriptPos++];
    Console.WriteLine(prompt + line);
    return line;
}

var wordRegexp = new Regex("^[a-z]{3,}$");

HashSet<string> LoadDictionary(string fname)
{
    var dic = new HashSet<string>();
    if (!File.Exists(fname))
    {
        Console.WriteLine("File not found: " + fname);
        return dic;
    }
    foreach (var line in File.ReadLines(fname))
    {
        string w = line.Trim().ToLowerInvariant();
        if (wordRegexp.IsMatch(w)) dic.Add(w);
    }
    return dic;
}

string Capitalize(string s) => s.Length == 0 ? s : char.ToUpperInvariant(s[0]) + s.Substring(1).ToLowerInvariant();

List<string> GetPlayers()
{
    string names = ReadScripted("Space separated list of contestants (leave empty for single player): ").Trim();
    if (names.Length == 0) return new List<string> { "User" };
    return names.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries).Select(Capitalize).ToList();
}

bool IsWordiff(List<string> wordiffs, string word, HashSet<string> dic, bool comment = true)
{
    if (!dic.Contains(word))
    {
        if (comment) Console.WriteLine("That word is not in my dictionary");
        return false;
    }
    if (wordiffs.Contains(word))
    {
        if (comment) Console.WriteLine("That word was already used.");
        return false;
    }
    string prev = wordiffs[wordiffs.Count - 1];
    if (word.Length < prev.Length) return IsWordiffRemoval(word, prev, comment);
    if (word.Length > prev.Length) return IsWordiffInsertion(word, prev, comment);
    return IsWordiffChange(word, prev, comment);
}

bool IsWordiffRemoval(string word, string prev, bool comment)
{
    bool ans = false;
    for (int i = 0; i < prev.Length; i++)
        if (prev.Remove(i, 1) == word) { ans = true; break; }
    if (!ans && comment) Console.WriteLine("Word is not derived by removal of one letter.");
    return ans;
}

bool IsWordiffInsertion(string word, string prev, bool comment)
{
    var diff = new int[26];
    foreach (char c in word) diff[c - 'a']++;
    foreach (char c in prev) diff[c - 'a']--;
    int extra = 0;
    foreach (int d in diff) if (d > 0) extra += d;
    if (extra != 1)
    {
        if (comment) Console.WriteLine("More than one character insertion difference.");
        return false;
    }
    bool ans = false;
    for (int i = 0; i < word.Length; i++)
        if (word.Remove(i, 1) == prev) { ans = true; break; }
    if (!ans && comment) Console.WriteLine("Word is not derived by insertion of one letter.");
    return ans;
}

bool IsWordiffChange(string word, string prev, bool comment)
{
    int diffcount = 0;
    for (int i = 0; i < word.Length; i++)
        if (word[i] != prev[i]) diffcount++;
    if (diffcount != 1)
    {
        if (comment) Console.WriteLine("More or less than exactly one character changed.");
        return false;
    }
    return true;
}

// Valid alternative words, in alphabetical order, at most `limit` of them.
List<string> CouldHaveGot(List<string> wordiffs, HashSet<string> dic, int limit = 10)
{
    var found = dic.Where(w => !wordiffs.Contains(w) && IsWordiff(wordiffs, w, dic, false)).ToList();
    found.Sort(string.CompareOrdinal);
    return found.Take(limit).ToList();
}

Console.WriteLine("--- WELCOME TO WORDIFF ---");
Console.WriteLine("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.");
Console.WriteLine("Example: CAT -> COAT -> BOAT -> BOT");
Console.WriteLine(new string('-', 26));

Console.WriteLine("Initializing dictionary...");
var dic = LoadDictionary("rsc/words.txt");
if (dic.Count == 0)
{
    Console.WriteLine("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.");
    return;
}

// The start word must be three or four letters long
if (!dic.Contains(startWord) || (startWord.Length != 3 && startWord.Length != 4))
    throw new InvalidOperationException("bad start word");
var history = new List<string> { startWord };

var players = GetPlayers();
Console.WriteLine("\nStarting word: " + startWord);

for (int turn = 0; ; turn++)
{
    string name = players[turn % players.Count];
    string word = ReadScripted($"{name} ({history[history.Count - 1]}): ").Trim().ToLowerInvariant();
    if (IsWordiff(history, word, dic))
    {
        history.Add(word);
    }
    else
    {
        Console.WriteLine($"\nGAME OVER {name}!");
        var suggestions = CouldHaveGot(history, dic);
        if (suggestions.Count > 0)
            Console.WriteLine("You could have used: " + string.Join(", ", suggestions));
        break;
    }
}
