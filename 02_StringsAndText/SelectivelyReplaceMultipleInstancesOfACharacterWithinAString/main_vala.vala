// Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string tr_string(string old_string, HashTable<string, HashTable<int, string>> rep_dict) {
    var seen = new HashTable<string, int>(str_hash, str_equal);
    var new_chars = new StringBuilder();
    for (int k = 0; k < old_string.length; k++) {
        string c = old_string.substring(k, 1);
        int i = (seen.contains(c) ? seen.get(c) : 0) + 1;
        seen.set(c, i);
        if (rep_dict.contains(c) && rep_dict.get(c).contains(i)) {
            new_chars.append(rep_dict.get(c).get(i));
        } else {
            new_chars.append(c);
        }
    }
    return new_chars.str;
}

void main() {
    var rep = new HashTable<string, HashTable<int, string>>(str_hash, str_equal);
    var a = new HashTable<int, string>(direct_hash, direct_equal);
    a.set(1, "A");
    a.set(2, "B");
    a.set(4, "C");
    a.set(5, "D");
    var b = new HashTable<int, string>(direct_hash, direct_equal);
    b.set(1, "E");
    var r = new HashTable<int, string>(direct_hash, direct_equal);
    r.set(2, "F");
    rep.set("a", a);
    rep.set("b", b);
    rep.set("r", r);
    print("abracadabra -> %s\n", tr_string("abracadabra", rep));
}
