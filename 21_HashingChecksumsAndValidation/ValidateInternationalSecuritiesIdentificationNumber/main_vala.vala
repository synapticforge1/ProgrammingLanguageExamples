// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
bool check_isin (string a) {
    if (a.length != 12) return false;
    int[] s = new int[24];
    int j = 0;
    for (int i = 0; i < 12; i++) {
        int c = (int) a[i];
        if (c >= '0' && c <= '9') {
            if (i < 2) return false;
            s[j++] = c - '0';
        } else if (c >= 'A' && c <= 'Z') {
            if (i == 11) return false;
            int k = c - 'A' + 10;
            s[j++] = k / 10;
            s[j++] = k % 10;
        } else {
            return false;
        }
    }

    int v = 0;
    for (int i = j - 2; i >= 0; i -= 2) {
        int k = 2 * s[i];
        v += k > 9 ? k - 9 : k;
    }
    for (int i = j - 1; i >= 0; i -= 2) {
        v += s[i];
    }
    return v % 10 == 0;
}

void main () {
    string[] tests = { "US0378331005", "US0373831005", "U50378331005", "US03378331005",
                       "AU0000XVGZA3", "AU0000VXGZA3", "FR0000988040" };
    var sb = new StringBuilder ("[");
    for (int i = 0; i < tests.length; i++) {
        if (i > 0) sb.append (", ");
        sb.append (check_isin (tests[i]) ? "True" : "False");
    }
    sb.append ("]");
    print ("%s\n", sb.str);
}
