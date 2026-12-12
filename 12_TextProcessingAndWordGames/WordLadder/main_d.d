// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.file : readText;
import std.string : splitLines, strip, toLower;
import std.array : array;

string[] words;

// Returns true if strings s1 and s2 (same length) differ by exactly one character.
bool oneAway(string s1, string s2) {
    int diff = 0;
    foreach (i; 0 .. s1.length)
        if (s1[i] != s2[i] && ++diff > 1)
            return false;
    return diff == 1;
}

int find(string w) {
    foreach (i, x; words)
        if (x == w)
            return cast(int) i;
    return -1;
}

// Breadth-first search over the words of the same length, neighbours in word-list order.
void wordLadder(string from, string to) {
    int s = find(from), t = find(to);
    if (s < 0) { writefln("Word '%s' not in dictionary.", from); return; }
    if (t < 0) { writefln("Word '%s' not in dictionary.", to); return; }
    size_t len = from.length;
    auto parent = new int[words.length];
    auto queue = new int[words.length];
    parent[] = -2;
    int head = 0, tail = 0;
    parent[s] = -1;
    queue[tail++] = s;
    while (head < tail) {
        int cur = queue[head++];
        foreach (i; 0 .. words.length) {
            if (parent[i] != -2 || words[i].length != len || !oneAway(words[i], words[cur]))
                continue;
            parent[i] = cur;
            if (i == t) {
                int[] path;
                for (int k = cast(int) i; k != -1; k = parent[k]) path ~= k;
                foreach_reverse (k; 0 .. path.length)
                    write(words[path[k]], k ? " -> " : "\n");
                return;
            }
            queue[tail++] = cast(int) i;
        }
    }
    writefln("%s can not be turned into %s", from, to);
}

void main() {
    foreach (line; readText("rsc/unixdict.txt").splitLines()) {
        auto w = line.strip().toLower();
        if (w.length > 0) words ~= w;
    }
    wordLadder("boy", "man");
    wordLadder("girl", "lady");
    wordLadder("john", "jane");
    wordLadder("alien", "drool");
    wordLadder("child", "adult");
}
