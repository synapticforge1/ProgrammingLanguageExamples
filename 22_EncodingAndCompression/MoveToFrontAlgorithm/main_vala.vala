// Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
// Transliterated from main_cs.cs (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
char[] new_table () {
    var t = new char[26];
    for (int i = 0; i < 26; i++) {
        t[i] = (char) ('a' + i);
    }
    return t;
}

void move_to_front (char[] table, int idx) {
    char c = table[idx];
    for (int j = idx; j > 0; j--) {
        table[j] = table[j - 1];
    }
    table[0] = c;
}

int[] encode (string input) {
    var table = new_table ();
    int[] output = {};
    for (int k = 0; k < input.length; k++) {
        char c = (char) input[k];
        for (int i = 0; i < 26; i++) {
            if (table[i] == c) {
                output += i;
                move_to_front (table, i);
                break;
            }
        }
    }
    return output;
}

string decode (int[] input) {
    var table = new_table ();
    var output = new StringBuilder ();
    foreach (int n in input) {
        output.append_c (table[n]);
        move_to_front (table, n);
    }
    return output.str;
}

void main () {
    string[] test_inputs = { "broood", "bananaaa", "hiphophiphop" };
    foreach (string s in test_inputs) {
        int[] encoding = encode (s);
        string decoded = decode (encoding);
        var list = new StringBuilder ();
        for (int i = 0; i < encoding.length; i++) {
            if (i > 0) {
                list.append (", ");
            }
            list.append (encoding[i].to_string ());
        }
        print ("%14s encodes to [%s], decodes back to '%s'\n", "'" + s + "'", list.str, decoded);
        assert (decoded == s);
    }
}
