// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Decode a UTF-8 string into code points.
unichar[] decode(string s) {
    unichar[] cp = {};
    int i = 0;
    unichar c;
    while (s.get_next_char(ref i, out c)) {
        cp += c;
    }
    return cp;
}

// 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
int[] wordle(unichar[] answer, unichar[] guess) {
    int n = guess.length;
    unichar[] copy = new unichar[n];
    int[] result = new int[n];
    for (int i = 0; i < n; i++) {
        copy[i] = answer[i];
    }
    for (int i = 0; i < n; i++) {
        if (guess[i] == copy[i]) {
            copy[i] = 0;
            result[i] = 2;
        }
    }
    for (int i = 0; i < n; i++) {
        if (result[i] == 2) continue;
        for (int j = 0; j < n; j++) {
            if (copy[j] == guess[i]) {
                copy[j] = 0;
                result[i] = 1;
                break;
            }
        }
    }
    return result;
}

void main() {
    string[] names = { "gray", "amber", "green" };
    string[,] pairs = {
        { "ALLOW", "LOLLY" }, { "CHANT", "LATTE" }, { "ROBIN", "ALERT" },
        { "ROBIN", "SONIC" }, { "ROBIN", "ROBIN" }, { "BULLY", "LOLLY" },
        { "ADAPT", "SÅLÅD" }, { "Ukraine", "Ukraíne" }, { "BBAAB", "BBBBBAA" },
        { "BBAABBB", "AABBBAA" }
    };
    print("Target -> Guess -> Scores\n\n");
    for (int p = 0; p < pairs.length[0]; p++) {
        string target = pairs[p, 0];
        string guess = pairs[p, 1];
        unichar[] a = decode(target);
        unichar[] g = decode(guess);
        if (a.length != 5) {
            print("%s: Expected 5 character target.\n", target);
        } else if (g.length != 5) {
            print("%s: Expected 5 character guess.\n", guess);
        } else {
            int[] res = wordle(a, g);
            var nums = new StringBuilder();
            var words = new StringBuilder();
            for (int j = 0; j < 5; j++) {
                if (j > 0) {
                    nums.append(", ");
                    words.append(" ");
                }
                nums.append(res[j].to_string());
                words.append(names[res[j]]);
            }
            print("%s -> %s -> [%s] -> %s\n", target, guess, nums.str, words.str);
        }
    }
}
