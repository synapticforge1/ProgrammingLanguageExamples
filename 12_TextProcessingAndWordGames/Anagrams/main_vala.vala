// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string sort_letters (string word) {
    string s = word.dup ();
    unowned uint8[] chars = s.data;
    for (int i = 1; i < chars.length; i++) {
        uint8 c = chars[i];
        int j = i - 1;
        while (j >= 0 && chars[j] > c) {
            chars[j + 1] = chars[j];
            j--;
        }
        chars[j + 1] = c;
    }
    return s;
}

void main () {
    string contents;
    try {
        FileUtils.get_contents ("rsc/unixdict.txt", out contents);
    } catch (FileError e) {
        stderr.printf ("%s\n", e.message);
        return;
    }
    var anagram = new HashTable<string, GenericArray<string>> (str_hash, str_equal);
    var order = new GenericArray<string> ();   // keys in first-seen order, so the output is deterministic
    uint count = 0;
    foreach (unowned string word in contents.split ("\n")) {
        if (word == "") continue;
        string key = sort_letters (word);
        var list = anagram.lookup (key);
        if (list == null) {
            list = new GenericArray<string> ();
            anagram.insert (key, list);
            order.add (key);
        }
        list.add (word);
        if (list.length > count) count = list.length;
    }
    foreach (unowned string key in order.data) {
        var list = anagram.lookup (key);
        if (list.length >= count) {
            var sb = new StringBuilder ("[");
            for (int i = 0; i < list.length; i++) {
                if (i > 0) sb.append (", ");
                sb.append ("'" + list[i] + "'");
            }
            sb.append ("]");
            print ("%s\n", sb.str);
        }
    }
}
