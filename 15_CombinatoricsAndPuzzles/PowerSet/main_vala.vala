// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const int[] S = { 0, 1, 2, 3 };

// A subset is a bit mask over S; bit k set means S[k] is in the subset.
string repr (uint[] r) {
    var sb = new StringBuilder ();
    sb.append_c ('[');
    for (int i = 0; i < r.length; i++) {
        if (i > 0) sb.append (", ");
        sb.append_c ('[');
        bool first = true;
        for (int k = 0; k < S.length; k++) {
            if (((r[i] >> k) & 1) == 1) {
                if (!first) sb.append (", ");
                sb.append (S[k].to_string ());
                first = false;
            }
        }
        sb.append_c (']');
    }
    sb.append_c (']');
    return sb.str;
}

void main () {
    uint[] r = { 0 };
    for (int k = 0; k < S.length; k++) {
        string text = repr (r);
        print ("r: %-55s e: %d\n", text, S[k]);
        int n = r.length;
        for (int j = 0; j < n; j++) {
            r += r[j] | (1u << k);
        }
    }
    print ("\npowersetlist([0, 1, 2, 3]) =\n  %s\n", repr (r));
}
