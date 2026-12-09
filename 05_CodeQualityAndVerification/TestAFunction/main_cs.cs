// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated to run as one program with plain asserts instead of MSTest (D14). See ATTRIBUTION.md. The test data is main_py.py's.
static bool IsPalindrome(string s) => s.Length <= 1 || (s[0] == s[^1] && IsPalindrome(s[1..^1]));
static bool IsPalindromeNonRecursive(string s)
{
    for (int i = 0, j = s.Length - 1; i < j; i++, j--)
        if (s[i] != s[j]) return false;
    return true;
}
static void AreEqual(bool expected, bool actual)
{
    if (expected != actual) throw new Exception($"Assert.AreEqual failed. Expected:<{expected}>. Actual:<{actual}>.");
}

var cases = new (string, bool)[] { ("", true), ("a", true), ("aa", true), ("baa", false), ("baab", true),
    ("ba_ab", true), ("ba_ ab", false), ("ba _ ab", true), ("abab", false) };
foreach (var (input, expected) in cases)
{
    AreEqual(expected, IsPalindrome(input));
    AreEqual(expected, IsPalindromeNonRecursive(input));
}
var x = string.Concat(Enumerable.Repeat("ab", 1 << 15));
AreEqual(true, x.Length == 65536);
var longPalindrome = x + new string(x.Reverse().ToArray());
AreEqual(true, IsPalindromeNonRecursive(longPalindrome));
AreEqual(true, longPalindrome.Length == 131072);
Console.WriteLine("All tests passed!");
