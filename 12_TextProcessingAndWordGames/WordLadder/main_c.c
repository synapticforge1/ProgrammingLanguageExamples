// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Transliterated from main_cpp.cpp (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static char **words;
static int count;

// Returns 1 if strings s1 and s2 (same length) differ by exactly one character.
static int one_away(const char *s1, const char *s2) {
    int diff = 0;
    for (; *s1; s1++, s2++)
        if (*s1 != *s2 && ++diff > 1)
            return 0;
    return diff == 1;
}

static int find(const char *w) {
    for (int i = 0; i < count; i++)
        if (strcmp(words[i], w) == 0)
            return i;
    return -1;
}

// Breadth-first search over the words of the same length, neighbours in word-list order.
static void word_ladder(const char *from, const char *to) {
    int s = find(from), t = find(to);
    if (s < 0) { printf("Word '%s' not in dictionary.\n", from); return; }
    if (t < 0) { printf("Word '%s' not in dictionary.\n", to); return; }
    size_t len = strlen(from);
    int *parent = malloc(count * sizeof(int));
    int *queue = malloc(count * sizeof(int));
    for (int i = 0; i < count; i++) parent[i] = -2;
    int head = 0, tail = 0;
    parent[s] = -1;
    queue[tail++] = s;
    while (head < tail) {
        int cur = queue[head++];
        for (int i = 0; i < count; i++) {
            if (parent[i] != -2 || strlen(words[i]) != len || !one_away(words[i], words[cur]))
                continue;
            parent[i] = cur;
            if (i == t) {
                int path[256], n = 0;
                for (int k = i; k != -1; k = parent[k]) path[n++] = k;
                for (int k = n - 1; k >= 0; k--)
                    printf("%s%s", words[path[k]], k ? " -> " : "\n");
                free(parent); free(queue);
                return;
            }
            queue[tail++] = i;
        }
    }
    printf("%s can not be turned into %s\n", from, to);
    free(parent); free(queue);
}

int main(void) {
    FILE *f = fopen("rsc/unixdict.txt", "r");
    if (!f) { fprintf(stderr, "Cannot open file rsc/unixdict.txt\n"); return 1; }
    char line[256];
    int cap = 1024;
    words = malloc(cap * sizeof(char *));
    while (fgets(line, sizeof line, f)) {
        size_t n = strlen(line);
        while (n > 0 && isspace((unsigned char)line[n - 1])) line[--n] = 0;
        if (n == 0) continue;
        for (size_t i = 0; i < n; i++) line[i] = (char)tolower((unsigned char)line[i]);
        if (count == cap) { cap *= 2; words = realloc(words, cap * sizeof(char *)); }
        words[count++] = strdup(line);
    }
    fclose(f);
    word_ladder("boy", "man");
    word_ladder("girl", "lady");
    word_ladder("john", "jane");
    word_ladder("alien", "drool");
    word_ladder("child", "adult");
    return 0;
}
