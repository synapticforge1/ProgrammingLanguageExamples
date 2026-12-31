// Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
bool deranged(string a, string b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
        if (a[i] == b[i]) return false;
    }
    return true;
}

// the word's letters in sorted order (insertion sort)
string sort_letters(string s) {
    var sb = new StringBuilder();
    for (int i = 0; i < s.length; i++) {
        char c = s[i];
        int p = sb.str.length;
        while (p > 0 && sb.str[p - 1] > c) p--;
        sb.insert(p, ((char) c).to_string());
    }
    return sb.str;
}

void main() {
    string text;
    try {
        FileUtils.get_contents("rsc/unixdict.txt", out text);
    } catch (FileError e) {
        print("Error: could not read rsc/unixdict.txt\n");
        return;
    }

    var m = new HashTable<string, GenericArray<string>>(str_hash, str_equal);
    int best_len = 0;
    string w1 = "", w2 = "";

    foreach (string w in text.split("\n")) {
        // don't bother: too short to beat current record
        if (w.length <= best_len) continue;

        // save strings in map, with sorted string as key
        string k = sort_letters(w);
        unowned GenericArray<string>? group = m.lookup(k);
        if (group == null) {
            var g = new GenericArray<string>();
            g.add(w);
            m.insert(k, g);
            continue;
        }

        for (int i = 0; i < group.length; i++) {
            string c = group[i];
            if (deranged(w, c)) {
                best_len = w.length;
                w1 = c;
                w2 = w;
                break;
            }
        }
        group.add(w);
    }

    print("%s %s\n", w1, w2);
}
