// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    string chars = "NDEOKGELW".down();
    int[] grid_count = new int[26];
    for (int i = 0; i < chars.length; i++) {
        grid_count[chars[i] - 'a']++;
    }
    char mid = chars[4];

    string content;
    try {
        FileUtils.get_contents("rsc/unixdict.txt", out content);
    } catch (FileError e) {
        print("Error: could not read rsc/unixdict.txt\n");
        return;
    }

    string[] found = {};
    foreach (unowned string line in content.split("\n")) {
        string word = line.strip().down();
        if (word.length < 3 || word.length > 9) continue;
        if (word.index_of_char(mid) < 0) continue;
        int[] count = new int[26];
        bool ok = true;
        for (int i = 0; i < word.length; i++) {
            int c = word[i] - 'a';
            if (c < 0 || c >= 26) {
                ok = false;
                break;
            }
            count[c]++;
            if (count[c] > grid_count[c]) {
                ok = false;
                break;
            }
        }
        if (ok) found += word;
    }
    print("Found %d words:\n", found.length);
    foreach (string w in found) {
        print("%s\n", w);
    }
}
