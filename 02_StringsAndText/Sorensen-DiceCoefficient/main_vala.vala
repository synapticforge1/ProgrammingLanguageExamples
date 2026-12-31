// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The multiset intersection marks each matched token of the second phrase as used.

class Tokens {
    public string[] t;
}

// convert a phrase into bigram tokens of its words
string[] tokenizetext(string txt) {
    string[] arr = {};
    foreach (string wrd in txt.down().split(" ")) {
        if (wrd.length == 0) continue;
        int idx = 0, prev = 0, cur = 0, count = 0;
        unichar c;
        while (true) {
            cur = idx;
            if (!wrd.get_next_char(ref idx, out c)) break;
            if (count >= 1) arr += wrd.substring(prev, idx - prev);
            prev = cur;
            count++;
        }
        if (count == 1) arr += wrd;
    }
    return arr;
}

// Sorenson-Dice similarity of multisets
double sorenson_dice(string[] bc1, string[] bc2) {
    bool[] used = new bool[bc2.length];
    int inter = 0;
    foreach (string a in bc1) {
        for (int j = 0; j < bc2.length; j++) {
            if (!used[j] && a == bc2[j]) {
                used[j] = true;
                inter++;
                break;
            }
        }
    }
    return 2.0 * inter / (bc1.length + bc2.length);
}

void main() {
    string text;
    try {
        FileUtils.get_contents("rsc/tasklist_sorenson.txt", out text);
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        return;
    }
    string[] alltasks = text.split("\n");
    int count = alltasks.length;
    Tokens[] taskbigrams = new Tokens[count];
    for (int i = 0; i < count; i++) {
        taskbigrams[i] = new Tokens();
        taskbigrams[i].t = tokenizetext(alltasks[i]);
    }
    double[] vals = new double[count];
    bool[] picked = new bool[count];
    string[] tests = { "Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers" };
    foreach (string testtext in tests) {
        string[] bt = tokenizetext(testtext);
        for (int i = 0; i < count; i++) {
            vals[i] = sorenson_dice(bt, taskbigrams[i].t);
            picked[i] = false;
        }
        print("\n%s:\n", testtext);
        // the five best: value descending, ties by task text descending (byte order)
        for (int r = 0; r < 5; r++) {
            int best = -1;
            for (int i = 0; i < count; i++) {
                if (picked[i]) continue;
                if (best < 0 || vals[i] > vals[best] || (vals[i] == vals[best] && strcmp(alltasks[i], alltasks[best]) > 0)) best = i;
            }
            picked[best] = true;
            print("  %.6f  %s\n", vals[best], alltasks[best]);
        }
    }
}
