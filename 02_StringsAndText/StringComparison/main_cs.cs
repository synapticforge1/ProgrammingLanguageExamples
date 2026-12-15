// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static void Report(string a, string b, int c)
{
    Console.WriteLine();
    if (c < 0) Console.WriteLine($"{a} is strictly less than {b}");
    if (c <= 0) Console.WriteLine($"{a} is less than or equal to {b}");
    if (c > 0) Console.WriteLine($"{a} is strictly greater than {b}");
    if (c >= 0) Console.WriteLine($"{a} is greater than or equal to {b}");
    if (c == 0) Console.WriteLine($"{a} is equal to {b}");
    if (c != 0) Console.WriteLine($"{a} is not equal to {b}");
}

// string.CompareOrdinal compares UTF-16 code units, like the < of other languages.
static void CompareStr(string a, string b) => Report($"'{a}'", $"'{b}'", string.CompareOrdinal(a, b));
static void CompareInt(int a, int b) => Report($"{a}", $"{b}", a.CompareTo(b));

CompareStr("YUP", "YUP");
CompareStr("BALL", "BELL");
CompareStr("24", "123");
CompareInt(24, 123);
CompareInt(5, 5);
