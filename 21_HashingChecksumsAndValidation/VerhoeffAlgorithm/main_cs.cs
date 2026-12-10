// Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Linq;

int[][] multiplicationTable = {
    new[] { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 },
    new[] { 1, 2, 3, 4, 0, 6, 7, 8, 9, 5 },
    new[] { 2, 3, 4, 0, 1, 7, 8, 9, 5, 6 },
    new[] { 3, 4, 0, 1, 2, 8, 9, 5, 6, 7 },
    new[] { 4, 0, 1, 2, 3, 9, 5, 6, 7, 8 },
    new[] { 5, 9, 8, 7, 6, 0, 4, 3, 2, 1 },
    new[] { 6, 5, 9, 8, 7, 1, 0, 4, 3, 2 },
    new[] { 7, 6, 5, 9, 8, 2, 1, 0, 4, 3 },
    new[] { 8, 7, 6, 5, 9, 3, 2, 1, 0, 4 },
    new[] { 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 },
};

int[] inv = { 0, 4, 3, 2, 1, 5, 6, 7, 8, 9 };

int[][] permutationTable = {
    new[] { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 },
    new[] { 1, 5, 7, 6, 2, 8, 3, 0, 9, 4 },
    new[] { 5, 8, 0, 3, 7, 9, 6, 1, 4, 2 },
    new[] { 8, 9, 1, 6, 0, 4, 3, 5, 2, 7 },
    new[] { 9, 4, 5, 3, 1, 2, 6, 8, 7, 0 },
    new[] { 4, 2, 8, 6, 5, 7, 3, 9, 0, 1 },
    new[] { 2, 7, 9, 3, 8, 0, 6, 4, 1, 5 },
    new[] { 7, 0, 4, 6, 9, 1, 3, 2, 5, 8 },
};

// Validation: true if the last digit of n is a correct check digit.
// Check digit mode: returns the check digit for n. n is a digit string (any length).
object VerhoeffChecksum(string n, bool validate, bool terse, bool verbose)
{
    if (verbose)
    {
        Console.WriteLine($"\n{(validate ? "Validation" : "Check digit")} calculations for {n}:\n\n i  ni  p[i,ni]   c\n------------------");
    }
    int c = 0;
    var dig = (validate ? n : n + "0").Reverse().ToArray();
    for (int i = 0; i < dig.Length; i++)
    {
        int ni = dig[i] - '0';
        int p = permutationTable[i % 8][ni];
        c = multiplicationTable[c][p];
        if (verbose)
        {
            Console.WriteLine($"{i,2}  {dig[i]}      {p}    {c}");
        }
    }
    if (verbose && !validate)
    {
        Console.WriteLine($"\ninv({c}) = {inv[c]}");
    }
    if (!terse)
    {
        if (validate)
            Console.WriteLine($"\nThe validation for '{n}' is {(c == 0 ? "correct" : "incorrect")}.");
        else
            Console.WriteLine($"\nThe check digit for '{n}' is {inv[c]}.");
    }
    return validate ? c == 0 : inv[c];
}

(string, bool, bool, bool)[] testCases = {
    ("236", false, false, true),
    ("2363", true, false, true),
    ("2369", true, false, true),
    ("12345", false, false, true),
    ("123451", true, false, true),
    ("123459", true, false, true),
    ("123456789012", false, false, false),
    ("1234567890120", true, false, false),
    ("1234567890129", true, false, false),
};

foreach (var (n, va, t, ve) in testCases)
{
    VerhoeffChecksum(n, va, t, ve);
}
