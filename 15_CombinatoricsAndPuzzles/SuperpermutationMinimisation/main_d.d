// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_c.c (the Rosetta Code D solution implements only the greedy algorithm and needs a missing module). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
import std.stdio, std.algorithm, std.math, std.format, std.array, std.string, std.datetime.stopwatch;

enum MAXN = 7;

/// All arrangements of the first k characters of s by position, in lexicographic index order.
string[] permutations(string s, size_t k) {
    string[] result;
    bool[] used = new bool[k];
    char[] cur = new char[k];
    void rec(size_t depth) {
        if (depth == k) {
            result ~= cur.idup;
            return;
        }
        foreach (i; 0 .. k) {
            if (used[i]) continue;
            used[i] = true;
            cur[depth] = s[i];
            rec(depth + 1);
            used[i] = false;
        }
    }
    rec(0);
    return result;
}

string[] allPerms(size_t n) {
    return permutations("ABCDEFGHIJKLMNOPQRSTUVWXYZ"[0 .. n], n);
}

void check(string sp, string[] perms) {
    foreach (p; perms)
        if (!sp.canFind(p)) {
            stderr.writeln("Not every permutation is in the superpermutation");
            assert(0);
        }
}

/// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
string sPerm0(size_t n) {
    auto perms = allPerms(n);
    bool[string] toFind;
    foreach (p; perms[1 .. $]) toFind[p] = true;
    string sp = perms[0];
    while (toFind.length > 0) {
        bool done = false;
        for (size_t skip = 1; skip < n && !done; skip++) {
            auto trials = permutations(sp[$ - n .. $], skip);
            foreach (t; trials) {
                string trialPerm = sp[$ - (n - skip) .. $] ~ t;
                if (trialPerm in toFind) {
                    sp ~= t;
                    toFind.remove(trialPerm);
                    done = true;
                    break;
                }
            }
        }
    }
    check(sp, perms);
    return sp;
}

/// Concatenate all perms, last to first, if not already part of the concatenation.
string sPerm1(size_t n) {
    auto perms = allPerms(n);
    string sp;
    foreach_reverse (p; perms)
        if (!sp.canFind(p)) sp ~= p;
    check(sp, perms);
    return sp;
}

/// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
string sPerm2(size_t n) {
    auto perms = allPerms(n);
    string sp;
    long lo = 0, hi = cast(long) perms.length - 1;
    while (lo <= hi) {
        string nxt = perms[lo++];
        if (!sp.canFind(nxt)) sp ~= nxt;
        if (lo <= hi) {
            nxt = perms[hi--];
            if (!sp.canFind(nxt)) sp ~= nxt;
        }
    }
    check(sp, perms);
    return sp;
}

/// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
string sPerm3(size_t n, int sign) {
    auto perms = allPerms(n);
    bool[] taken = new bool[perms.length];
    string sp;
    foreach (_; 0 .. perms.length) {
        string lastN = sp.length < n ? sp : sp[$ - n .. $];
        size_t m = lastN.length;
        long best = -1, bestVal = -1_000_000;
        foreach (i, p; perms) {
            if (taken[i]) continue;
            int score = 0;
            foreach (j; 0 .. (n < m ? n : m)) score += p[j] == lastN[j];
            if (sign * score > bestVal) { bestVal = sign * score; best = i; }
        }
        taken[best] = true;
        if (!sp.canFind(perms[best])) sp ~= perms[best];
    }
    check(sp, perms);
    return sp;
}

string sPerm3Max(size_t n) { return sPerm3(n, 1); }
string sPerm3Min(size_t n) { return sPerm3(n, -1); }

struct Algo {
    string name;
    string doc;
    string function(size_t) func;
}

void main() {
    Algo[] algos = [
        Algo("s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", &sPerm0),
        Algo("s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", &sPerm1),
        Algo("s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", &sPerm2),
        Algo("s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", &sPerm3Max),
        Algo("s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", &sPerm3Min),
    ];
    long[MAXN + 1] longest;
    long f = 1;
    foreach (n; 0 .. MAXN + 1) {
        if (n > 0) f *= n;
        longest[n] = f * n;
    }
    double[] weight = new double[algos.length];
    double[] runtime = new double[algos.length];

    writeln("Generate a short Superpermutation of n characters A... as a string using various algorithms.");
    foreach (a, algo; algos) {
        writef("\n###\n### %s\n###\n", algo.name);
        writef("\n%s\n\n", algo.doc);
        weight[a] = 1.0;
        StopWatch watch;
        foreach (n; 1 .. MAXN + 1) {
            watch.start();
            long len = algo.func(n).length;
            watch.stop();
            double r = cast(double) len / cast(double) longest[n];
            double wt = r * r;
            writefln("  For N=%d: SP length %5d Max: %5d Weight: %5.2f", n, len, longest[n], wt);
            weight[a] *= wt;
        }
        weight[a] = 1.0 / pow(weight[a], 1.0 / MAXN);
        writefln("%29s Overall Weight: %5.2f", "", weight[a]);
        runtime[a] = watch.peek.total!"hnsecs" / 1e7;
        stdout.flush();
        stderr.writefln("  %s: %.1f seconds", algo.name, runtime[a]);
    }

    writef("\n###\n### Algorithms ordered by shortest superpermutations first\n###\n");
    size_t[] order = [0, 1, 2, 3, 4];
    for (size_t i = 1; i < order.length; i++)
        for (size_t j = i; j > 0 && weight[order[j]] > weight[order[j - 1]]; j--)
            swap(order[j], order[j - 1]);
    foreach (i; order) writefln("%12s (%.3f)", algos[i].name, weight[i]);
    stdout.flush();

    stderr.writeln("\n###\n### Algorithms ordered by shortest runtime first\n###");
    order = [0, 1, 2, 3, 4];
    for (size_t i = 1; i < order.length; i++)
        for (size_t j = i; j > 0 && runtime[order[j]] < runtime[order[j - 1]]; j--)
            swap(order[j], order[j - 1]);
    foreach (i; order) stderr.writefln("%12s (%.3f)", algos[i].name, runtime[i]);
}
