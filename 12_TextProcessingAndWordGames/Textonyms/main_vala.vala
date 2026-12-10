// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const string LOCAL_PATH = "rsc/unixdict.txt";
const string DIGITS = "22233344455566677778889999";

// digit text of a word, or null when it has a character outside a-z
string? to_num(string w) {
    var sb = new StringBuilder();
    for (int i = 0; i < w.length; i++) {
        uint8 c = (uint8) w[i];
        if (c < 'a' || c > 'z') return null;
        sb.append_c(DIGITS[c - 'a']);
    }
    return sb.str;
}

void main() {
    string text;
    try {
        FileUtils.get_contents(LOCAL_PATH, out text);
    } catch (FileError e) {
        print("Error: The file '%s' was not found.\n", LOCAL_PATH);
        return;
    }
    var counts = new HashTable<string, int>(str_hash, str_equal);
    var lists = new HashTable<string, string>(str_hash, str_equal);
    var word_set = new HashTable<string, bool>(str_hash, str_equal);
    int total = 0;
    int reject = 0;
    foreach (string line in text.down().split("\n")) {
        string w = line.strip();
        if (w == "") continue;
        total++;
        word_set[w] = true;
        string? num = to_num(w);
        if (num == null) {
            reject++;
            continue;
        }
        if (counts.contains(num)) {
            counts[num] = counts[num] + 1;
            lists[num] = lists[num] + ", " + w;
        } else {
            counts[num] = 1;
            lists[num] = w;
        }
    }
    int more_than_one = 0;
    int max_per_num = 0;
    foreach (string k in counts.get_keys()) {
        int n = counts[k];
        if (n > 1) more_than_one++;
        if (n > max_per_num) max_per_num = n;
    }

    print("Read %d words from '%s'\n", total, LOCAL_PATH);
    print("\nThere are %d words in %s which can be represented by the Textonyms mapping.\n", total - reject, LOCAL_PATH);
    print("They require %u digit combinations to represent them.\n", counts.size());
    print("%d digit combinations represent Textonyms.\n", more_than_one);
    print("\nThe numbers mapping to the most words map to %d words each:\n", max_per_num);
    var most = new List<string>();
    foreach (string k in counts.get_keys()) {
        if (counts[k] == max_per_num) most.append(k);
    }
    most.sort(strcmp);
    foreach (string k in most) {
        print("  %s maps to: %s\n", k, lists[k]);
    }

    // Interactive conversions: fixed moves instead of stdin, so the output is deterministic
    string[] script = { "269", "paw", "home", "12", "9999999999", "" };
    foreach (string move in script) {
        print("\nType a number or a word to get the translation and textonyms: %s\n", move);
        string inp = move.strip().down();
        if (inp == "") {
            print("Thank you\n");
            break;
        }
        bool all_digits = true;
        for (int i = 0; i < inp.length; i++) {
            if (inp[i] < '2' || inp[i] > '9') all_digits = false;
        }
        if (all_digits) {
            if (lists.contains(inp)) {
                print("  Number %s has the following textonyms in the dictionary: %s\n", inp, lists[inp]);
            } else {
                print("  Number %s has no textonyms in the dictionary.\n", inp);
            }
        } else {
            string? num = to_num(inp);
            if (num != null) {
                string w = lists.contains(num) ? lists[num] : "";
                print("  Word %s is%s in the dictionary and is number %s with textonyms: %s\n",
                      inp, word_set.contains(inp) ? "" : "n't", num, w);
            } else {
                print("  I don't understand '%s'\n", inp);
            }
        }
    }
}
