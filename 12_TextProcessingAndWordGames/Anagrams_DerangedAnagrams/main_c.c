// Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D99): a word with more than nine of one letter is skipped; the nodes of the tree have room for counts 0 to 9.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// Letter lookup by frequency.  This is to reduce word insertion time.
const char *freq = "zqxjkvbpygfwmucldrhsnioate";
int char_to_idx[128];

// Trie structure of sorts
struct word {
    const char *w;
    struct word *next;
};

union node {
    union node *down[10];
    struct word *list[10];
};

int deranged(const char *s1, const char *s2)
{
    int i;
    for (i = 0; s1[i]; i++)
        if (s1[i] == s2[i]) return 0;
    return 1;
}

int count_letters(const char *s, unsigned char *c)
{
    int i, len;
    memset(c, 0, 26);
    for (len = i = 0; s[i]; i++) {
        if (s[i] < 'a' || s[i] > 'z')
            return 0;
        len++;
        if (++c[char_to_idx[(unsigned char)s[i]]] > 9)
            return 0;
    }
    return len;
}

const char * insert(union node *root, const char *s, unsigned char *cnt)
{
    int i;
    union node *n;
    struct word *v, *w = 0;

    for (i = 0; i < 25; i++, root = n) {
        if (!(n = root->down[cnt[i]]))
            root->down[cnt[i]] = n = calloc(1, sizeof(union node));
    }

    w = malloc(sizeof(struct word));
    w->w = s;
    w->next = root->list[cnt[25]];
    root->list[cnt[25]] = w;

    for (v = w->next; v; v = v->next) {
        if (deranged(w->w, v->w))
            return v->w;
    }
    return 0;
}

int main(int c, char **v)
{
    int i, j = 0;
    char *words;
    long size;

    FILE *fp = fopen(c < 2 ? "rsc/unixdict.txt" : v[1], "rb");
    if (!fp) return 1;
    fseek(fp, 0, SEEK_END);
    size = ftell(fp);
    fseek(fp, 0, SEEK_SET);

    words = malloc(size + 1);
    size = (long)fread(words, 1, size, fp);
    words[size] = '\0';
    fclose(fp);

    union node root = {{0}};
    unsigned char cnt[26];
    int best_len = 0;
    const char *b1 = 0, *b2 = 0;

    for (i = 0; freq[i]; i++)
        char_to_idx[(unsigned char)freq[i]] = i;

    /* count words, change newline to null */
    for (i = j = 0; i < size; i++) {
        if (words[i] != '\n') continue;
        words[i] = '\0';

        if (i - j > best_len && count_letters(words + j, cnt)) {
            const char *match = insert(&root, words + j, cnt);

            if (match) {
                best_len = i - j;
                b1 = words + j;
                b2 = match;
            }
        }

        j = ++i;
    }

    if (best_len) printf("%s %s\n", b2, b1);

    return 0;
}
