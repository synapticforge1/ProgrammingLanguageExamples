// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
var rawText = File.ReadAllText("rsc/Traceback.txt").Replace("\r\n", "\n");
foreach (var p in rawText.Split("\n\n"))
{
    if (p.Contains("SystemError"))
    {
        int index = p.IndexOf("Traceback (most recent call last):", StringComparison.Ordinal);
        if (index != -1)
        {
            Console.WriteLine(p.Substring(index));
            Console.WriteLine("----------------");
        }
    }
}
