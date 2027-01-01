// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
import std::io;
import std::math;
import std::time;

const int MAXN = 7;
const int MAXP = 5040;     // MAXN!
const int MAXSP = 40000;   // longer than MAXN * MAXN!

// Permutations are stored flat, MAXN chars apiece.
char[MAXP * MAXN] allperms;
int nperms;
char[MAXSP] sp;
int splen;
char[720 * MAXN] trials;

// All arrangements of the k characters of s by position, in lexicographic index order (like itertools.permutations).
fn void permute(char* s, int k, int depth, bool* used, char* cur, char* out, int* cnt)
{
    if (depth == k)
    {
        for (int i = 0; i < k; i++) out[*cnt * MAXN + i] = cur[i];
        (*cnt)++;
        return;
    }
    for (int i = 0; i < k; i++)
    {
        if (used[i]) continue;
        used[i] = true;
        cur[depth] = s[i];
        permute(s, k, depth + 1, used, cur, out, cnt);
        used[i] = false;
    }
}

fn int gen_perms(char* s, int k, char* out)
{
    bool[MAXN] used;
    char[MAXN] cur;
    for (int i = 0; i < MAXN; i++) used[i] = false;
    int cnt = 0;
    permute(s, k, 0, &used, &cur, out, &cnt);
    return cnt;
}

fn void setup(int n)
{
    char[MAXN] chars;
    for (int i = 0; i < n; i++) chars[i] = (char)('A' + i);
    nperms = gen_perms(&chars, n, &allperms);
}

// Binary search for the n chars at p among the sorted perms.
fn int find_perm(char* p, int n)
{
    int lo = 0;
    int hi = nperms - 1;
    while (lo <= hi)
    {
        int mid = (lo + hi) / 2;
        int c = 0;
        for (int i = 0; i < n; i++)
        {
            char a = p[i];
            char b = allperms[mid * MAXN + i];
            if (a != b) { c = a < b ? -1 : 1; break; }
        }
        if (c == 0) return mid;
        if (c < 0) { hi = mid - 1; } else { lo = mid + 1; }
    }
    return -1;
}

// Is the n-char perm at q a substring of sp?
fn bool contains(char* q, int n)
{
    for (int s = 0; s + n <= splen; s++)
    {
        int j = 0;
        while (j < n && sp[s + j] == q[j]) j++;
        if (j == n) return true;
    }
    return false;
}

fn void append(char* q, int n)
{
    for (int i = 0; i < n; i++) sp[splen + i] = q[i];
    splen += n;
}

fn void check(int n)
{
    for (int i = 0; i < nperms; i++)
    {
        if (!contains(&allperms[i * MAXN], n))
        {
            io::eprintn("Not every permutation is in the superpermutation");
            return;
        }
    }
}

// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
fn void s_perm0(int n)
{
    bool[MAXP] tofind;
    setup(n);
    for (int i = 0; i < nperms; i++) tofind[i] = true;
    tofind[0] = false;
    int left = nperms - 1;
    splen = 0;
    append(&allperms, n);
    while (left > 0)
    {
        bool done = false;
        for (int skip = 1; skip < n && !done; skip++)
        {
            int nt = gen_perms(&sp[splen - n], skip, &trials);
            for (int t = 0; t < nt; t++)
            {
                char[MAXN] buf;
                for (int i = 0; i < n - skip; i++) buf[i] = sp[splen - (n - skip) + i];
                for (int i = 0; i < skip; i++) buf[n - skip + i] = trials[t * MAXN + i];
                int idx = find_perm(&buf, n);
                if (idx >= 0 && tofind[idx])
                {
                    append(&trials[t * MAXN], skip);
                    tofind[idx] = false;
                    left--;
                    done = true;
                    break;
                }
            }
        }
        if (!done)
        {
            io::eprintn("no progress");
            return;
        }
    }
    check(n);
}

// Concatenate all perms, last to first, if not already part of the concatenation.
fn void s_perm1(int n)
{
    setup(n);
    splen = 0;
    for (int i = nperms - 1; i >= 0; i--)
    {
        if (!contains(&allperms[i * MAXN], n)) append(&allperms[i * MAXN], n);
    }
    check(n);
}

// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
fn void s_perm2(int n)
{
    setup(n);
    splen = 0;
    int lo = 0;
    int hi = nperms - 1;
    while (lo <= hi)
    {
        int nxt = lo++;
        if (!contains(&allperms[nxt * MAXN], n)) append(&allperms[nxt * MAXN], n);
        if (lo <= hi)
        {
            nxt = hi--;
            if (!contains(&allperms[nxt * MAXN], n)) append(&allperms[nxt * MAXN], n);
        }
    }
    check(n);
}

// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
fn void s_perm3(int n, int sign)
{
    bool[MAXP] taken;
    setup(n);
    for (int i = 0; i < nperms; i++) taken[i] = false;
    splen = 0;
    for (int left = nperms; left > 0; left--)
    {
        int start = splen < n ? 0 : splen - n;
        int m = splen - start;
        int best = -1;
        int best_val = -1000000;
        for (int i = 0; i < nperms; i++)
        {
            if (taken[i]) continue;
            int score = 0;
            for (int j = 0; j < n && j < m; j++)
            {
                if (allperms[i * MAXN + j] == sp[start + j]) score++;
            }
            if (sign * score > best_val)
            {
                best_val = sign * score;
                best = i;
            }
        }
        taken[best] = true;
        if (!contains(&allperms[best * MAXN], n)) append(&allperms[best * MAXN], n);
    }
    check(n);
}

fn void s_perm3_max(int n) { s_perm3(n, 1); }
fn void s_perm3_min(int n) { s_perm3(n, -1); }

alias AlgoFn = fn void(int);

struct Algo
{
    String name;
    String doc;
    AlgoFn func;
}

fn void main()
{
    Algo[5] algos = {
        { "s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", &s_perm0 },
        { "s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", &s_perm1 },
        { "s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", &s_perm2 },
        { "s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", &s_perm3_max },
        { "s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", &s_perm3_min },
    };
    int na = 5;
    long[MAXN + 1] longest;
    double[5] weight;
    double[5] runtime;
    long f = 1;
    for (int n = 0; n <= MAXN; n++)
    {
        if (n > 0) f *= n;
        longest[n] = f * n;
    }

    io::printn("Generate a short Superpermutation of n characters A... as a string using various algorithms.");
    for (int a = 0; a < na; a++)
    {
        io::printf("\n###\n### %s\n###\n", algos[a].name);
        io::printf("\n%s\n\n", algos[a].doc);
        weight[a] = 1.0;
        for (int n = 1; n <= MAXN; n++)
        {
            Clock start = clock::now();
            algos[a].func(n);
            NanoDuration elapsed = start.to_now();
            runtime[a] += (double)(long)elapsed / 1e9;
            long len = splen;
            double r = (double)len / (double)longest[n];
            double wt = r * r;
            io::printf("  For N=%d: SP length %5d Max: %5d Weight: %5.2f\n", n, len, longest[n], wt);
            weight[a] *= wt;
        }
        weight[a] = 1.0 / math::pow(weight[a], 1.0 / MAXN);
        io::printf("                              Overall Weight: %5.2f\n", weight[a]);
        io::eprintfn("  %s: %.1f seconds", algos[a].name, runtime[a]);
    }

    io::printn("\n###\n### Algorithms ordered by shortest superpermutations first\n###");
    int[5] order = { 0, 1, 2, 3, 4 };
    for (int i = 1; i < na; i++)
    {
        for (int j = i; j > 0 && weight[order[j]] > weight[order[j - 1]]; j--)
        {
            int t = order[j];
            order[j] = order[j - 1];
            order[j - 1] = t;
        }
    }
    for (int i = 0; i < na; i++)
    {
        String name = algos[order[i]].name;
        for (usz k = name.len; k < 12; k++) io::print(" ");
        io::printf("%s (%.3f)\n", name, weight[order[i]]);
    }

    io::eprintn("\n###\n### Algorithms ordered by shortest runtime first\n###");
    order = { 0, 1, 2, 3, 4 };
    for (int i = 1; i < na; i++)
    {
        for (int j = i; j > 0 && runtime[order[j]] < runtime[order[j - 1]]; j--)
        {
            int t = order[j];
            order[j] = order[j - 1];
            order[j - 1] = t;
        }
    }
    for (int i = 0; i < na; i++)
    {
        String name = algos[order[i]].name;
        for (usz k = name.len; k < 12; k++) io::eprint(" ");
        io::eprintfn("%s (%.3f)", name, runtime[order[i]]);
    }
}
