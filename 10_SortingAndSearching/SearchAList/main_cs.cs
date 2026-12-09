// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string[] haystack = { "Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo" };
foreach (var needle in new[] { "Washington", "Bush" })
{
    int idx = Array.IndexOf(haystack, needle);
    if (idx < 0) Console.WriteLine($"{needle} is not in haystack");
    else Console.WriteLine($"{idx} {needle}");
}
