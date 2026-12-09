// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_py.py (shared test data and output). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { char text[32]; int level; int parent; } Node;
typedef struct { Node n[64]; int count; char indent[16]; } Outline;

/* split a line into leading blanks and content, like the Python split_line */
static void split_line(const char *line, char *blank, char *content) {
    size_t i = 0;
    while (line[i] == ' ' || line[i] == '\t') i++;
    if (line[i] == '\0') { strcpy(blank, line); strcpy(content, " "); return; }
    memcpy(blank, line, i); blank[i] = '\0';
    strcpy(content, line + i);
}

/* returns 0 on success, otherwise fills err */
static int parse(const char *text, Outline *o, char *err) {
    char lines[64][64];
    int nl = 0;
    const char *p = text;
    for (;;) {
        const char *e = strchr(p, '\n');
        size_t len = e ? (size_t)(e - p) : strlen(p);
        memcpy(lines[nl], p, len); lines[nl][len] = '\0'; nl++;
        if (!e) break;
        p = e + 1;
    }
    strcpy(o->indent, "    ");
    char blank[64], content[64];
    for (int i = 0; i < nl; i++) {
        split_line(lines[i], blank, content);
        if (blank[0]) { strcpy(o->indent, blank); break; }
    }
    if (strchr(o->indent, ' ') && strchr(o->indent, '\t')) {
        strcpy(err, "Mixed tabs and spaces are not allowed");
        return 1;
    }
    int ilen = (int)strlen(o->indent);
    o->count = 1;
    o->n[0].text[0] = '\0'; o->n[0].level = 0; o->n[0].parent = -1;
    int parent = 0, prev = 0;
    for (int i = 0; i < nl; i++) {
        split_line(lines[i], blank, content);
        int blen = (int)strlen(blank);
        int cur = blen / ilen;
        if (cur * ilen != blen) { sprintf(err, "Invalid indentation on line %d", i); return 1; }
        if (cur > prev) parent = i;
        else if (cur < prev) {
            parent = -1;
            for (int k = o->count - 1; k >= 0; k--) if (o->n[k].level == cur) { parent = k; break; }
        }
        prev = cur;
        Node *nd = &o->n[o->count++];
        strcpy(nd->text, content); nd->level = cur + 1; nd->parent = parent;
    }
    return 0;
}

static int sort_mode; /* 0 = as given, 1 = ascending, 2 = descending */

static const Outline *cur_outline;
static int cmp_idx(const void *a, const void *b) {
    int c = strcmp(cur_outline->n[*(const int *)a].text, cur_outline->n[*(const int *)b].text);
    return sort_mode == 2 ? -c : c;
}

static void render(const Outline *o, int node) {
    const Node *nd = &o->n[node];
    for (int i = 0; i < nd->level; i++) fputs(o->indent, stdout);
    printf("%s\n", nd->text);
    int kids[64], nk = 0;
    for (int i = 0; i < o->count; i++) if (o->n[i].parent == node) kids[nk++] = i;
    if (sort_mode) { cur_outline = o; qsort(kids, nk, sizeof(int), cmp_idx); }
    for (int i = 0; i < nk; i++) render(o, kids[i]);
}

static void show(const char *title, const Outline *o, int mode) {
    sort_mode = mode;
    printf("%s", title);
    render(o, 0);
    printf("\n");
}

int main(void) {
    const char *spaces = "\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon";
    const char *tabs = "\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon";
    const char *bad1 = "\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu";
    const char *bad2 = "\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon";
    static Outline o;
    char err[80];

    parse(spaces, &o, err);
    show("Given the text containing spaces: ", &o, 0);
    show("The ascending sorted text is: ", &o, 1);
    show("The descending sorted text is: ", &o, 2);
    parse(tabs, &o, err);
    show("Given the text containing tabs: ", &o, 0);
    show("The ascending sorted text is: ", &o, 1);
    show("The descending sorted text is: ", &o, 2);

    printf("Trying to parse the first bad outline:\n");
    if (parse(bad1, &o, err)) printf("Error: %s\n", err);
    printf("Trying to parse the second bad outline:\n");
    if (parse(bad2, &o, err)) printf("Error: %s\n", err);
    return 0;
}
