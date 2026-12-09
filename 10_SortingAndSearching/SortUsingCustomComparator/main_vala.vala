// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// descending length, then ascending case-insensitive order
int mycmp(string l, string r) {
    if (l.length != r.length)
        return r.length - l.length;
    return strcmp(l.down(), r.down());
}

void main() {
    string[] strings = { "Here", "are", "some", "sample", "strings", "to", "be", "sorted" };
    // insertion sort driven by the custom comparator
    for (int i = 1; i < strings.length; i++) {
        string key = strings[i];
        int j = i - 1;
        while (j >= 0 && mycmp(strings[j], key) > 0) {
            strings[j + 1] = strings[j];
            j--;
        }
        strings[j + 1] = key;
    }
    print("%s\n", string.joinv(" ", strings));
}
