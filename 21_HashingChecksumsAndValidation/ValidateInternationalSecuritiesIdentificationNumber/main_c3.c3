// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn bool check_isin(String a)
{
    int[24] s;
    int j = 0;
    if (a.len != 12) return false;
    for (int i = 0; i < 12; i++)
    {
        int k = a[i];
        if (k >= '0' && k <= '9')
        {
            if (i < 2) return false;
            s[j++] = k - '0';
        }
        else if (k >= 'A' && k <= 'Z')
        {
            if (i == 11) return false;
            k -= 'A' - 10;
            s[j++] = k / 10;
            s[j++] = k % 10;
        }
        else
        {
            return false;
        }
    }

    int v = 0;
    for (int i = j - 2; i >= 0; i -= 2)
    {
        int k = 2 * s[i];
        v += k > 9 ? k - 9 : k;
    }
    for (int i = j - 1; i >= 0; i -= 2)
    {
        v += s[i];
    }
    return v % 10 == 0;
}

fn void main()
{
    String[7] test = { "US0378331005", "US0373831005", "U50378331005",
                       "US03378331005", "AU0000XVGZA3", "AU0000VXGZA3",
                       "FR0000988040" };
    io::print("[");
    for (int i = 0; i < 7; i++)
    {
        io::print(check_isin(test[i]) ? "True" : "False");
        io::print(i == 6 ? "]\n" : ", ");
    }
}
