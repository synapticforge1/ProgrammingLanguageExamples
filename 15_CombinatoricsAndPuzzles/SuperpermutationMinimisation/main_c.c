// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_py.py (the Rosetta Code C solution implements a different algorithm). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <time.h>

#define MAXN 7
#define MAXP 5040    /* MAXN! */
#define MAXSP 40000  /* longer than MAXN * MAXN! */

typedef char Perm[MAXN + 1];

static Perm allperms[MAXP];
static int nperms;
static char sp[MAXSP];
static Perm trials[720];

/* All arrangements of the k characters of s by position, in lexicographic index order (like itertools.permutations). */
static void permute(const char *s, int k, int depth, int *used, char *cur, Perm *out, int *cnt)
{
    if (depth == k) {
        cur[k] = '\0';
        memcpy(out[(*cnt)++], cur, k + 1);
        return;
    }
    for (int i = 0; i < k; i++) {
        if (used[i]) continue;
        used[i] = 1;
        cur[depth] = s[i];
        permute(s, k, depth + 1, used, cur, out, cnt);
        used[i] = 0;
    }
}

static int gen_perms(const char *s, int k, Perm *out)
{
    int used[MAXN] = {0};
    char cur[MAXN + 1];
    int cnt = 0;
    permute(s, k, 0, used, cur, out, &cnt);
    return cnt;
}

static void setup(int n)
{
    char chars[MAXN + 1];
    memcpy(chars, "ABCDEFGHIJKLMNOPQRSTUVWXYZ", n);
    chars[n] = '\0';
    nperms = gen_perms(chars, n, allperms);
}

static int find_perm(const char *p, int n)
{
    int lo = 0, hi = nperms - 1;
    while (lo <= hi) {
        int mid = (lo + hi) / 2;
        int c = strncmp(p, allperms[mid], n);
        if (c == 0) return mid;
        if (c < 0) hi = mid - 1; else lo = mid + 1;
    }
    return -1;
}

static void check(void)
{
    for (int i = 0; i < nperms; i++)
        if (!strstr(sp, allperms[i])) {
            fprintf(stderr, "Not every permutation is in the superpermutation\n");
            exit(1);
        }
}

/* Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars. */
static void s_perm0(int n)
{
    static char tofind[MAXP];
    setup(n);
    memset(tofind, 1, nperms);
    tofind[0] = 0;
    int left = nperms - 1;
    strcpy(sp, allperms[0]);
    while (left > 0) {
        int done = 0;
        for (int skip = 1; skip < n && !done; skip++) {
            int len = (int)strlen(sp);
            int nt = gen_perms(sp + len - n, skip, trials);
            for (int t = 0; t < nt; t++) {
                char buf[MAXN + 1];
                memcpy(buf, sp + len - (n - skip), n - skip);
                memcpy(buf + n - skip, trials[t], skip);
                buf[n] = '\0';
                int idx = find_perm(buf, n);
                if (idx >= 0 && tofind[idx]) {
                    strcat(sp, trials[t]);
                    tofind[idx] = 0;
                    left--;
                    done = 1;
                    break;
                }
            }
        }
        if (!done) { fprintf(stderr, "no progress\n"); exit(1); }
    }
    check();
}

/* Concatenate all perms, last to first, if not already part of the concatenation. */
static void s_perm1(int n)
{
    setup(n);
    sp[0] = '\0';
    for (int i = nperms - 1; i >= 0; i--)
        if (!strstr(sp, allperms[i])) strcat(sp, allperms[i]);
    check();
}

/* Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation. */
static void s_perm2(int n)
{
    setup(n);
    sp[0] = '\0';
    int lo = 0, hi = nperms - 1;
    while (lo <= hi) {
        char *nxt = allperms[lo++];
        if (!strstr(sp, nxt)) strcat(sp, nxt);
        if (lo <= hi) {
            nxt = allperms[hi--];
            if (!strstr(sp, nxt)) strcat(sp, nxt);
        }
    }
    check();
}

/* First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars. */
static void s_perm3(int n, int sign)
{
    static char taken[MAXP];
    setup(n);
    memset(taken, 0, nperms);
    sp[0] = '\0';
    for (int left = nperms; left > 0; left--) {
        int len = (int)strlen(sp);
        const char *lastn = len < n ? sp : sp + len - n;
        int m = (int)strlen(lastn);
        int best = -1, best_val = -1000000;
        for (int i = 0; i < nperms; i++) {
            if (taken[i]) continue;
            int score = 0;
            for (int j = 0; j < n && j < m; j++) score += allperms[i][j] == lastn[j];
            if (sign * score > best_val) { best_val = sign * score; best = i; }
        }
        taken[best] = 1;
        if (!strstr(sp, allperms[best])) strcat(sp, allperms[best]);
    }
    check();
}

static void s_perm3_max(int n) { s_perm3(n, 1); }
static void s_perm3_min(int n) { s_perm3(n, -1); }

typedef struct {
    const char *name;
    const char *doc;
    void (*func)(int);
} Algo;

int main(void)
{
    Algo algos[] = {
        {"s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", s_perm0},
        {"s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", s_perm1},
        {"s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", s_perm2},
        {"s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", s_perm3_max},
        {"s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", s_perm3_min},
    };
    const int na = 5;
    long longest[MAXN + 1];
    double weight[5], runtime[5];
    for (int n = 0, f = 1; n <= MAXN; n++) {
        if (n > 0) f *= n;
        longest[n] = (long)f * n;
    }

    printf("Generate a short Superpermutation of n characters A... as a string using various algorithms.\n");
    for (int a = 0; a < na; a++) {
        printf("\n###\n### %s\n###\n", algos[a].name);
        printf("\n%s\n\n", algos[a].doc);
        weight[a] = 1.0;
        runtime[a] = 0.0;
        for (int n = 1; n <= MAXN; n++) {
            clock_t start = clock();
            algos[a].func(n);
            runtime[a] += (double)(clock() - start) / CLOCKS_PER_SEC;
            long len = (long)strlen(sp);
            double r = (double)len / (double)longest[n];
            double wt = r * r;
            printf("  For N=%d: SP length %5ld Max: %5ld Weight: %5.2f\n", n, len, longest[n], wt);
            weight[a] *= wt;
        }
        weight[a] = 1.0 / pow(weight[a], 1.0 / MAXN);
        printf("%*s Overall Weight: %5.2f\n", 29, "", weight[a]);
        fflush(stdout);
        fprintf(stderr, "  %s: %.1f seconds\n", algos[a].name, runtime[a]);
    }

    printf("\n###\n### Algorithms ordered by shortest superpermutations first\n###\n");
    int order[5] = {0, 1, 2, 3, 4};
    for (int i = 1; i < na; i++)
        for (int j = i; j > 0 && weight[order[j]] > weight[order[j - 1]]; j--) {
            int t = order[j]; order[j] = order[j - 1]; order[j - 1] = t;
        }
    for (int i = 0; i < na; i++) printf("%12s (%.3f)\n", algos[order[i]].name, weight[order[i]]);
    fflush(stdout);

    fprintf(stderr, "\n###\n### Algorithms ordered by shortest runtime first\n###\n");
    for (int i = 0; i < na; i++) order[i] = i;
    for (int i = 1; i < na; i++)
        for (int j = i; j > 0 && runtime[order[j]] < runtime[order[j - 1]]; j--) {
            int t = order[j]; order[j] = order[j - 1]; order[j - 1] = t;
        }
    for (int i = 0; i < na; i++) fprintf(stderr, "%12s (%.3f)\n", algos[order[i]].name, runtime[order[i]]);
    return 0;
}
