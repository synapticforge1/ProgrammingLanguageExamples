// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

#define MAXT 16
typedef struct { const char *t[MAXT]; int n; } List;

/* tokens: whitespace-separated words if the text has a space, else single characters */
static void toks(const char *s, List *l, char (*store)[8]) {
    l->n = 0;
    if (strchr(s, ' ')) {
        const char *p = s;
        while (*p) {
            int k = 0;
            while (p[k] && p[k] != ' ') k++;
            memcpy(store[l->n], p, k); store[l->n][k] = 0;
            l->t[l->n] = store[l->n]; l->n++;
            p += k; while (*p == ' ') p++;
        }
    } else {
        for (int i = 0; s[i]; i++) {
            store[l->n][0] = s[i]; store[l->n][1] = 0;
            l->t[l->n] = store[l->n]; l->n++;
        }
    }
}

static void join(const List *l, char *out) {
    out[0] = 0;
    for (int i = 0; i < l->n; i++) { if (i) strcat(out, " "); strcat(out, l->t[i]); }
}

static void order_disjoint(List *data, const List *items) {
    int idx[MAXT], used[MAXT] = {0}, k = 0;
    for (int i = 0; i < items->n; i++)
        for (int j = 0; j < data->n; j++)
            if (!used[j] && strcmp(data->t[j], items->t[i]) == 0) { used[j] = 1; idx[k++] = j; break; }
    for (int a = 1; a < k; a++) { int v = idx[a], b = a - 1; while (b >= 0 && idx[b] > v) { idx[b + 1] = idx[b]; b--; } idx[b + 1] = v; }
    for (int i = 0; i < k; i++) data->t[idx[i]] = items->t[i];
}

int main(void) {
    const char *cases[][2] = {
        {"the cat sat on the mat", "mat cat"}, {"the cat sat on the mat", "cat mat"},
        {"ABCABCABC", "CACA"}, {"ABCABDABE", "EADA"}, {"AB", "B"}, {"AB", "BA"}, {"ABBA", "BA"},
        {"", ""}, {"A", "A"}, {"AB", ""}, {"ABBA", "AB"}, {"ABAB", "AB"}, {"ABAB", "BABA"},
        {"ABCCBA", "ACAC"}, {"ABCCBA", "CACA"}};
    for (int c = 0; c < 15; c++) {
        List d, it; char sd[MAXT][8], si[MAXT][8], a[128], b[128], r[128];
        toks(cases[c][0], &d, sd); toks(cases[c][1], &it, si);
        join(&d, a); join(&it, b);
        char qa[130], qb[130];
        snprintf(qa, sizeof qa, "'%s'", a); snprintf(qb, sizeof qb, "'%s'", b);
        order_disjoint(&d, &it);
        join(&d, r);
        printf("Data M: %-24s Order N: %-9s -> M' '%s'\n", qa, qb, r);
    }
    return 0;
}
