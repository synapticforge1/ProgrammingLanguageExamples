// Rosetta Code: Burrows–Wheeler transform - https://rosettacode.org/wiki/Burrows%E2%80%93Wheeler_transform
// Transliterated from main_java.java (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const string STX = "\x02";
const string ETX = "\x03";

string? bwt(string s) {
    if (s.contains(STX) || s.contains(ETX))
        return null;
    string ss = STX + s + ETX;
    int len = ss.length;
    string[] table = new string[len];
    for (int i = 0; i < len; i++)
        table[i] = ss.substring(i) + ss.substring(0, i);
    sort_table(table);
    var sb = new StringBuilder();
    foreach (string row in table)
        sb.append_c(row[len - 1]);
    return sb.str;
}

// Plain byte-wise order, as strcmp gives it (no locale collation).
void sort_table(string[] table) {
    for (int i = 1; i < table.length; i++) {
        string key = table[i];
        int j = i - 1;
        while (j >= 0 && strcmp(table[j], key) > 0) {
            table[j + 1] = table[j];
            j--;
        }
        table[j + 1] = key;
    }
}

string ibwt(string r) {
    int len = r.length;
    string[] table = new string[len];
    for (int i = 0; i < len; i++)
        table[i] = "";
    for (int j = 0; j < len; j++) {
        for (int i = 0; i < len; i++)
            table[i] = r.substring(i, 1) + table[i];
        sort_table(table);
    }
    foreach (string row in table) {
        if (row.has_suffix(ETX))
            return row.substring(1, len - 2);
    }
    return "";
}

string make_printable(string s) {
    return s.replace(STX, "^").replace(ETX, "|");
}

void main() {
    string[] tests = {
        "banana",
        "appellee",
        "dogwood",
        "TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
        "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
        "\002ABC\003"
    };
    foreach (string test in tests) {
        print("%s\n", make_printable(test));
        print(" --> ");
        string? t = bwt(test);
        if (t == null) {
            print("String can't contain STX or ETX\n");
            continue;
        }
        print("%s\n", make_printable(t));
        print(" --> %s\n\n", ibwt(t));
    }
}
