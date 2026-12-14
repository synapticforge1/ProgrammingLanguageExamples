// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// permu: the suffix from num moves to the front, the prefix follows unchanged.
string permu (string alp, int num) {
    return alp.substring (num) + alp.substring (0, num);
}

string scramble_l (string l) {
    return l.substring (0, 1) + l.substring (2, 12) + l.substring (1, 1) + l.substring (14);
}

string scramble_r (string r) {
    return r.substring (1, 2) + r.substring (4, 11) + r.substring (3, 1) + r.substring (15) + r.substring (0, 1);
}

string do_chao (string msg, string lalpha, string ralpha, bool en, bool show) {
    var outp = new StringBuilder ();
    string l = lalpha;
    string r = ralpha;
    if (show) {
        print ("%s\n", string.nfill (54, '='));
        print ("          left:%s" + "right: \n", string.nfill (21, ' '));
        print ("%s\n", string.nfill (54, '='));
        print ("%s %s\n\n", l, r);
    }
    for (int i = 0; i < msg.length; i++) {
        string ch = msg.substring (i, 1);
        if (en) {
            int n = r.index_of (ch);
            l = permu (l, n);
            r = permu (r, n);
            outp.append (l.substring (0, 1));
        } else {
            int n = l.index_of (ch);
            r = permu (r, n);
            l = permu (l, n);
            outp.append (r.substring (0, 1));
        }
        l = scramble_l (l);
        r = scramble_r (r);
        if (show) {
            print ("%s %s\n", l, r);
        }
    }
    return outp.str;
}

void main () {
    string lalpha = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
    string ralpha = "PTLNBQDEOYSFAVZKGJRIHWXUMC";
    string msg = "WELLDONEISBETTERTHANWELLSAID";
    print ("L: %s\n", lalpha);
    print ("R: %s\n", ralpha);
    print ("I: %s\n", msg);
    string cipher = do_chao (msg, lalpha, ralpha, true, false);
    print ("O: %s\n\n", cipher);
    do_chao (msg, lalpha, ralpha, true, true);
    print ("\nD: %s\n", do_chao (cipher, lalpha, ralpha, false, false));
}
