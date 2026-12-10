// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from scripted_input instead of the keyboard, and the start word is fixed.
const string START_WORD = "boat";
const string[] scripted_input = { "alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty" };
int script_pos = 0;

// Stand-in for stdin.read_line(): print the prompt and the next scripted line.
string read_line(string prompt) {
    string line = scripted_input[script_pos++];
    print("%s%s\n", prompt, line);
    return line;
}

bool in_history(GenericArray<string> wordiffs, string w) {
    for (int i = 0; i < wordiffs.length; i++) {
        if (wordiffs[i] == w) return true;
    }
    return false;
}

string without_at(string s, int i) {
    return s.substring(0, i) + s.substring(i + 1);
}

bool is_wordiff(GenericArray<string> wordiffs, string word, HashTable<string, bool> dic, bool comment) {
    if (!dic.contains(word)) {
        if (comment) print("That word is not in my dictionary\n");
        return false;
    }
    if (in_history(wordiffs, word)) {
        if (comment) print("That word was already used.\n");
        return false;
    }
    string prev = wordiffs[wordiffs.length - 1];
    int wl = word.length;
    int pl = prev.length;
    if (wl < pl) {
        bool ok = false;
        for (int i = 0; i < pl && !ok; i++) {
            ok = without_at(prev, i) == word;
        }
        if (!ok && comment) print("Word is not derived by removal of one letter.\n");
        return ok;
    } else if (wl > pl) {
        int[] diff = new int[26];
        for (int i = 0; i < wl; i++) diff[word[i] - 'a']++;
        for (int i = 0; i < pl; i++) diff[prev[i] - 'a']--;
        int extra = 0;
        foreach (int d in diff) {
            if (d > 0) extra += d;
        }
        if (extra != 1) {
            if (comment) print("More than one character insertion difference.\n");
            return false;
        }
        bool ok = false;
        for (int i = 0; i < wl && !ok; i++) {
            ok = without_at(word, i) == prev;
        }
        if (!ok && comment) print("Word is not derived by insertion of one letter.\n");
        return ok;
    }
    int diffcount = 0;
    for (int i = 0; i < wl; i++) {
        if (word[i] != prev[i]) diffcount++;
    }
    if (diffcount != 1) {
        if (comment) print("More or less than exactly one character changed.\n");
        return false;
    }
    return true;
}

bool is_word_line(string w) {
    if (w.length < 3) return false;
    for (int i = 0; i < w.length; i++) {
        if (w[i] < 'a' || w[i] > 'z') return false;
    }
    return true;
}

void main() {
    print("--- WELCOME TO WORDIFF ---\n");
    print("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.\n");
    print("Example: CAT -> COAT -> BOAT -> BOT\n");
    print("--------------------------\n");

    print("Initializing dictionary...\n");
    var dic = new HashTable<string, bool>(str_hash, str_equal);
    var words = new GenericArray<string>(); // every distinct word, in file order
    string contents;
    try {
        FileUtils.get_contents("rsc/words.txt", out contents);
    } catch (FileError e) {
        print("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.\n");
        return;
    }
    foreach (string raw in contents.split("\n")) {
        string w = raw.strip().down();
        if (is_word_line(w) && !dic.contains(w)) {
            dic.insert(w, true);
            words.add(w);
        }
    }
    if (words.length == 0) {
        print("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.\n");
        return;
    }

    // The start word must be three or four letters long
    if (!dic.contains(START_WORD) || (START_WORD.length != 3 && START_WORD.length != 4)) {
        error("bad start word");
    }
    var wordiffs = new GenericArray<string>();
    wordiffs.add(START_WORD);

    string names = read_line("Space separated list of contestants (leave empty for single player): ").strip();
    var players = new GenericArray<string>();
    foreach (string n in names.split(" ")) {
        if (n == "") continue;
        players.add(n.substring(0, 1).up() + n.substring(1).down());
    }
    if (players.length == 0) players.add("User");
    print("\nStarting word: %s\n", START_WORD);

    int turn = 0;
    while (true) {
        string name = players[turn % players.length];
        turn++;
        string word = read_line("%s (%s): ".printf(name, wordiffs[wordiffs.length - 1])).strip().down();
        if (is_wordiff(wordiffs, word, dic, true)) {
            wordiffs.add(word);
        } else {
            print("\nGAME OVER %s!\n", name);
            // valid alternative words, in alphabetical order, at most ten of them
            var found = new GenericArray<string>();
            for (int i = 0; i < words.length; i++) {
                if (!in_history(wordiffs, words[i]) && is_wordiff(wordiffs, words[i], dic, false)) {
                    found.add(words[i]);
                }
            }
            found.sort(strcmp);
            if (found.length > 0) {
                var sb = new StringBuilder();
                for (int i = 0; i < found.length && i < 10; i++) {
                    if (i > 0) sb.append(", ");
                    sb.append(found[i]);
                }
                print("You could have used: %s\n", sb.str);
            }
            break;
        }
    }
}
