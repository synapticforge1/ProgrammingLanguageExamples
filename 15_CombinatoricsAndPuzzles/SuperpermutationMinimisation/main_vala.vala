// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
const int MAXN = 7;

// All arrangements of the characters of s by position, in lexicographic index order (like itertools.permutations).
void permute (string s, bool[] used, string cur, GenericArray<string> output) {
    if (cur.length == s.length) {
        output.add (cur);
        return;
    }
    for (int i = 0; i < s.length; i++) {
        if (used[i]) {
            continue;
        }
        used[i] = true;
        permute (s, used, cur + s.substring (i, 1), output);
        used[i] = false;
    }
}

GenericArray<string> permutations (string s) {
    var output = new GenericArray<string> ();
    bool[] used = new bool[s.length];
    permute (s, used, "", output);
    return output;
}

string all_chars (int n) {
    return "ABCDEFGHIJKLMNOPQRSTUVWXYZ".substring (0, n);
}

void check (string sp, GenericArray<string> allperms) {
    for (int i = 0; i < allperms.length; i++) {
        if (!sp.contains (allperms[i])) {
            stderr.printf ("Not every permutation is in the superpermutation\n");
            Process.exit (1);
        }
    }
}

// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
string s_perm0 (int n) {
    var allperms = permutations (all_chars (n));
    string sp = allperms[0];
    var tofind = new HashTable<string, bool> (str_hash, str_equal);
    for (int i = 1; i < allperms.length; i++) {
        tofind.insert (allperms[i], true);
    }
    while (tofind.size () > 0) {
        bool done = false;
        for (int skip = 1; skip < n && !done; skip++) {
            string tail = sp.substring (sp.length - n).substring (0, skip);
            var trials = permutations (tail);
            for (int t = 0; t < trials.length; t++) {
                string trial_add = trials[t];
                string trial_perm = (sp + trial_add).substring (sp.length + trial_add.length - n);
                if (tofind.contains (trial_perm)) {
                    sp += trial_add;
                    tofind.remove (trial_perm);
                    done = true;
                    break;
                }
            }
        }
        if (!done) {
            stderr.printf ("no progress\n");
            Process.exit (1);
        }
    }
    check (sp, allperms);
    return sp;
}

// (The perms of A, B, C... come out of permutations() already sorted, so the Python sorted() call is not needed.)

// Concatenate all perms, last to first, if not already part of the concatenation.
string s_perm1 (int n) {
    var allperms = permutations (all_chars (n));
    string sp = "";
    for (int i = allperms.length - 1; i >= 0; i--) {
        if (!sp.contains (allperms[i])) {
            sp += allperms[i];
        }
    }
    check (sp, allperms);
    return sp;
}

// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
string s_perm2 (int n) {
    var allperms = permutations (all_chars (n));
    string sp = "";
    int lo = 0;
    int hi = (int) allperms.length;  // perms[lo, hi) remain
    while (lo < hi) {
        string a = allperms[lo];
        lo++;
        if (!sp.contains (a)) {
            sp += a;
        }
        if (lo < hi) {
            hi--;
            string b = allperms[hi];
            if (!sp.contains (b)) {
                sp += b;
            }
        }
    }
    check (sp, allperms);
    return sp;
}

// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
string s_perm3 (int n, int sign) {
    var allperms = permutations (all_chars (n));
    var perms = new GenericArray<string> ();
    for (int i = 0; i < allperms.length; i++) {
        perms.add (allperms[i]);
    }
    string sp = "";
    while (perms.length > 0) {
        string lastn = sp.length < n ? sp : sp.substring (sp.length - n);
        int best = 0;
        int best_val = int.MIN;
        for (int i = 0; i < perms.length; i++) {
            string p = perms[i];
            int score = 0;
            for (int j = 0; j < p.length && j < lastn.length; j++) {
                if (p[j] == lastn[j]) {
                    score++;
                }
            }
            if (sign * score > best_val) {
                best_val = sign * score;
                best = i;
            }
        }
        string nxt = perms[best];
        perms.remove_index (best);
        if (!sp.contains (nxt)) {
            sp += nxt;
        }
    }
    check (sp, allperms);
    return sp;
}

string s_perm3_max (int n) {
    return s_perm3 (n, 1);
}

string s_perm3_min (int n) {
    return s_perm3 (n, -1);
}

// MAXN-th root of x (0 <= x <= 1) by bisection: the build here links no libm, so pow() is not available.
double nth_root (double x) {
    double lo = 0.0;
    double hi = 1.0;
    for (int it = 0; it < 200; it++) {
        double mid = (lo + hi) / 2.0;
        double p = 1.0;
        for (int k = 0; k < MAXN; k++) {
            p *= mid;
        }
        if (p < x) {
            lo = mid;
        } else {
            hi = mid;
        }
    }
    return (lo + hi) / 2.0;
}

string run_algo (int index, int n) {
    switch (index) {
    case 0: return s_perm0 (n);
    case 1: return s_perm1 (n);
    case 2: return s_perm2 (n);
    case 3: return s_perm3_max (n);
    default: return s_perm3_min (n);
    }
}

void main () {
    string[] names = { "s_perm0", "s_perm1", "s_perm2", "s_perm3_max", "s_perm3_min" };
    string[] docs = {
        "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars",
        "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.",
        "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.",
        "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...",
        "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ..."
    };
    int64[] longest = new int64[MAXN + 1];
    int64 f = 1;
    for (int n = 0; n <= MAXN; n++) {
        if (n > 0) {
            f *= n;
        }
        longest[n] = f * n;
    }

    print ("Generate a short Superpermutation of n characters A... as a string using various algorithms.\n");
    double[] weights = new double[names.length];
    double[] runtimes = new double[names.length];
    for (int ai = 0; ai < names.length; ai++) {
        print ("\n###\n### %s\n###\n", names[ai]);
        print ("\n%s\n\n", docs[ai]);
        double weight = 1.0;
        for (int n = 1; n <= MAXN; n++) {
            int64 start = get_monotonic_time ();
            int len = run_algo (ai, n).length;
            runtimes[ai] += (get_monotonic_time () - start) / 1e6;
            double r = (double) len / (double) longest[n];
            double wt = r * r;
            print ("  For N=%d: SP length %5d Max: %5d Weight: %5.2f\n", n, len, (int) longest[n], wt);
            weight *= wt;
        }
        weight = 1.0 / nth_root (weight);
        print ("%29s Overall Weight: %5.2f\n", "", weight);
        weights[ai] = weight;
        stdout.flush ();
        stderr.printf ("  %s: %.1f seconds\n", names[ai], runtimes[ai]);
    }

    print ("\n###\n### Algorithms ordered by shortest superpermutations first\n###\n");
    int[] order = { 0, 1, 2, 3, 4 };
    for (int i = 1; i < order.length; i++) {
        for (int j = i; j > 0 && weights[order[j]] > weights[order[j - 1]]; j--) {
            int t = order[j];
            order[j] = order[j - 1];
            order[j - 1] = t;
        }
    }
    foreach (int k in order) {
        print ("%12s (%.3f)\n", names[k], weights[k]);
    }
    stdout.flush ();

    stderr.printf ("\n###\n### Algorithms ordered by shortest runtime first\n###\n");
    order = { 0, 1, 2, 3, 4 };
    for (int i = 1; i < order.length; i++) {
        for (int j = i; j > 0 && runtimes[order[j]] < runtimes[order[j - 1]]; j--) {
            int t = order[j];
            order[j] = order[j - 1];
            order[j - 1] = t;
        }
    }
    foreach (int k in order) {
        stderr.printf ("%12s (%.3f)\n", names[k], runtimes[k]);
    }
}
