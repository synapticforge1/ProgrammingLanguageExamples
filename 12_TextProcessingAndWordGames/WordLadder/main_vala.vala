// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Transliterated from main_cpp.cpp (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// Returns true if strings s1 and s2 differ by one character.
bool one_away (string s1, string s2) {
    if (s1.length != s2.length)
        return false;
    int diff = 0;
    for (int i = 0; i < s1.length; i++) {
        if (s1[i] != s2[i]) {
            diff++;
            if (diff > 1)
                return false;
        }
    }
    return diff == 1;
}

// Breadth-first search over the words of the same length, neighbours in word-list order.
void word_ladder (string[] words, string from, string to) {
    int n = words.length;
    int s = -1;
    int t = -1;
    for (int i = 0; i < n; i++) {
        if (s < 0 && words[i] == from) s = i;
        if (t < 0 && words[i] == to) t = i;
    }
    if (s < 0) { print ("Word '%s' not in dictionary.\n", from); return; }
    if (t < 0) { print ("Word '%s' not in dictionary.\n", to); return; }
    int[] parent = new int[n];
    for (int i = 0; i < n; i++) parent[i] = -2;
    int[] queue = new int[n];
    int head = 0;
    int tail = 0;
    parent[s] = -1;
    queue[tail++] = s;
    while (head < tail) {
        int cur = queue[head++];
        for (int i = 0; i < n; i++) {
            if (parent[i] != -2 || !one_away (words[i], words[cur]))
                continue;
            parent[i] = cur;
            if (i == t) {
                string[] path = {};
                for (int k = i; k != -1; k = parent[k])
                    path += words[k];
                var sb = new StringBuilder ();
                for (int k = path.length - 1; k >= 0; k--) {
                    sb.append (path[k]);
                    if (k > 0) sb.append (" -> ");
                }
                print ("%s\n", sb.str);
                return;
            }
            queue[tail++] = i;
        }
    }
    print ("%s can not be turned into %s\n", from, to);
}

void main () {
    string contents;
    try {
        FileUtils.get_contents ("rsc/unixdict.txt", out contents);
    } catch (FileError e) {
        stderr.printf ("Cannot open file rsc/unixdict.txt\n");
        return;
    }
    string[] words = {};
    foreach (unowned string line in contents.split ("\n")) {
        string w = line.strip ().down ();
        if (w.length > 0)
            words += w;
    }
    word_ladder (words, "boy", "man");
    word_ladder (words, "girl", "lady");
    word_ladder (words, "john", "jane");
    word_ladder (words, "alien", "drool");
    word_ladder (words, "child", "adult");
}
