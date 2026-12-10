// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static bool CheckIsin(string a)
{
    if (a.Length != 12) return false;
    var s = new System.Collections.Generic.List<int>();
    for (int i = 0; i < 12; i++)
    {
        char c = a[i];
        if (c >= '0' && c <= '9')
        {
            if (i < 2) return false;
            s.Add(c - '0');
        }
        else if (c >= 'A' && c <= 'Z')
        {
            if (i == 11) return false;
            int k = c - 'A' + 10;
            s.Add(k / 10);
            s.Add(k % 10);
        }
        else
        {
            return false;
        }
    }

    int v = 0;
    for (int i = s.Count - 2; i >= 0; i -= 2)
    {
        int k = 2 * s[i];
        v += k > 9 ? k - 9 : k;
    }
    for (int i = s.Count - 1; i >= 0; i -= 2)
    {
        v += s[i];
    }
    return v % 10 == 0;
}

string[] tests = { "US0378331005", "US0373831005", "U50378331005", "US03378331005",
                   "AU0000XVGZA3", "AU0000VXGZA3", "FR0000988040" };
System.Console.WriteLine("[" + string.Join(", ", System.Linq.Enumerable.Select(tests, t => CheckIsin(t) ? "True" : "False")) + "]");
