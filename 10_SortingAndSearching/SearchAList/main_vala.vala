// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    string[] haystack = {"Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo"};
    string[] needles = {"Washington", "Bush"};
    foreach (var needle in needles) {
        int idx = -1;
        for (int i = 0; i < haystack.length; i++) {
            if (haystack[i] == needle) {
                idx = i;
                break;
            }
        }
        if (idx < 0) print("%s is not in haystack\n", needle);
        else print("%d %s\n", idx, needle);
    }
}
