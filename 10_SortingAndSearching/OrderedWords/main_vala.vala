// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
bool is_ordered(string w) {
    for (int i = 1; i < w.length; i++) {
        if (w[i - 1] > w[i]) return false;
    }
    return true;
}

void main() {
    string text;
    try {
        FileUtils.get_contents("rsc/unixdict.txt", out text);
    } catch (FileError e) {
        print("Error: Could not find the file at rsc/unixdict.txt\n");
        return;
    }
    int max_len = 0;
    string[] res = {};
    foreach (string line in text.split("\n")) {
        string w = line.strip();
        if (w == "" || !is_ordered(w)) continue;
        if (w.length > max_len) { max_len = w.length; res = {}; }
        if (w.length == max_len) res += w;
    }
    print("%s\n", string.joinv("\n", res));
}
