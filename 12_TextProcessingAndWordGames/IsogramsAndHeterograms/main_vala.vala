// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// Returns n when every character of the word is used exactly n times, else 0
int isogram_level(string word) {
    int[] counts = new int[256];
    string lower = word.down();
    for (int i = 0; i < lower.length; i++) counts[(uint8) lower[i]]++;
    int n = 0;
    foreach (int c in counts) {
        if (c == 0) continue;
        if (n == 0) n = c; else if (c != n) return 0;
    }
    return n;
}

// Largest n first, then longest word first, then alphabetical
int compare_entries(string a, string b) {
    int na = isogram_level(a), nb = isogram_level(b);
    if (na != nb) return nb - na;
    if (a.length != b.length) return b.length - a.length;
    return strcmp(a, b);
}

string py_list(string[] words, int from, int to) {
    var sb = new StringBuilder("[");
    for (int i = from; i < to; i++) {
        if (i > from) sb.append(", ");
        sb.append("'" + words[i] + "'");
    }
    sb.append("]");
    return sb.str;
}

void main() {
    string text;
    try {
        FileUtils.get_contents("rsc/unixdict.txt", out text);
    } catch (FileError e) {
        print("Error: Could not find the file at rsc/unixdict.txt\n");
        return;
    }
    string[] found = {};
    foreach (string line in text.split("\n")) {
        string w = line.strip();
        if (w == "") continue;
        int n = isogram_level(w);
        // n-isograms with n > 1, and heterograms (n = 1) with more than 10 characters
        if (n > 1 || (n == 1 && w.length > 10)) found += w;
    }
    qsort_with_data<string>(found, sizeof(string), (a, b) => compare_entries(a, b));

    // One line per n, from the largest n down
    int i = 0;
    while (i < found.length && isogram_level(found[i]) > 1) {
        int n = isogram_level(found[i]);
        int j = i;
        while (j < found.length && isogram_level(found[j]) == n) j++;
        print("(%d) %d-isograms: %s\n", j - i, n, py_list(found, i, j));
        i = j;
    }
    print("\n(%d) heterograms with more than 10 chars:\n", found.length - i);
    print("%s\n", py_list(found, i, found.length));
}
