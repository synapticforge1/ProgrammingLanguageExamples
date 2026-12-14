// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

#define WIDTH 25
#define MAXKIDS 4
#define MAXFLAT 16

/* nest form: a name and a (possibly empty) list of child nodes */
typedef struct Node {
    const char *name;
    struct Node *kids[MAXKIDS];
    int nkids;
} Node;

/* indent form: an ordered list of (depth, name) */
typedef struct {
    int depth;
    const char *name;
} Item;

static void add_kid(Node *parent, Node *kid) { parent->kids[parent->nkids++] = kid; }

static int to_indent(const Node *node, int depth, Item *flat, int n) {
    flat[n].depth = depth;
    flat[n].name = node->name;
    n++;
    for (int i = 0; i < node->nkids; i++) n = to_indent(node->kids[i], depth + 1, flat, n);
    return n;
}

/* Builds the nest below the node at flat[*pos] (already consumed); depth is the depth of its children. */
static void to_nest(const Item *flat, int count, int *pos, int depth, Node *parent, Node *pool, int *used) {
    while (*pos < count && flat[*pos].depth == depth) {
        Node *child = &pool[(*used)++];
        child->name = flat[*pos].name;
        child->nkids = 0;
        (*pos)++;
        add_kid(parent, child);
        to_nest(flat, count, pos, depth + 1, child, pool, used);
    }
}

/* Python repr of a nest node: ('name', [child, ...]) */
static int repr_node(const Node *n, char *out) {
    int len = sprintf(out, "('%s', [", n->name);
    for (int i = 0; i < n->nkids; i++) {
        if (i) len += sprintf(out + len, ", ");
        len += repr_node(n->kids[i], out + len);
    }
    len += sprintf(out + len, "])");
    return len;
}

static int repr_list(const Node *const *kids, int n, char *out) {
    int len = sprintf(out, "[");
    for (int i = 0; i < n; i++) {
        if (i) len += sprintf(out + len, ", ");
        len += repr_node(kids[i], out + len);
    }
    len += sprintf(out + len, "]");
    return len;
}

static void pp_node(const Node *n, int indent, int allow);

static void pp_list(const Node *const *kids, int n, int indent, int allow) {
    char rep[512];
    int len = repr_list(kids, n, rep);
    if (len <= WIDTH - indent - allow) {
        fputs(rep, stdout);
        return;
    }
    fputs("[", stdout);
    for (int i = 0; i < n; i++) {
        if (i) printf(",\n%*s", indent + 1, "");
        pp_node(kids[i], indent + 1, i == n - 1 ? allow + 1 : 1);
    }
    fputs("]", stdout);
}

/* pprint with width 25: break a node whose repr does not fit */
static void pp_node(const Node *n, int indent, int allow) {
    char rep[512];
    int len = repr_node(n, rep);
    if (len <= WIDTH - indent - allow) {
        fputs(rep, stdout);
        return;
    }
    printf("('%s',\n%*s", n->name, indent + 1, "");
    pp_list((const Node *const *)n->kids, n->nkids, indent + 1, allow + 1);
    fputs(")", stdout);
}

static void pp_indent(const Item *flat, int count) {
    char rep[512];
    int len = sprintf(rep, "[");
    for (int i = 0; i < count; i++) len += sprintf(rep + len, "%s(%d, '%s')", i ? ", " : "", flat[i].depth, flat[i].name);
    strcat(rep, "]");
    if ((int)strlen(rep) <= WIDTH) {
        puts(rep);
        return;
    }
    for (int i = 0; i < count; i++) printf("%s(%d, '%s')%s\n", i ? " " : "[", flat[i].depth, flat[i].name, i == count - 1 ? "]" : ",");
}

static int same(const Node *a, const Node *b) {
    if (strcmp(a->name, b->name) != 0 || a->nkids != b->nkids) return 0;
    for (int i = 0; i < a->nkids; i++)
        if (!same(a->kids[i], b->kids[i])) return 0;
    return 1;
}

int main(void) {
    Node code = {"code", {0}, 0}, comparison = {"comparison", {0}, 0}, wiki = {"wiki", {0}, 0};
    Node trolling = {"trolling", {0}, 0};
    Node rocks = {"rocks", {0}, 0}, mocks = {"mocks", {0}, 0}, root = {"RosettaCode", {0}, 0};
    add_kid(&rocks, &code);
    add_kid(&rocks, &comparison);
    add_kid(&rocks, &wiki);
    add_kid(&mocks, &trolling);
    add_kid(&root, &rocks);
    add_kid(&root, &mocks);

    puts("Start Nest format:");
    pp_node(&root, 0, 0);
    puts("");

    puts("\n... To Indent format:");
    Item flat[MAXFLAT];
    int count = to_indent(&root, 0, flat, 0);
    pp_indent(flat, count);

    puts("\n... To Nest format:");
    Node pool[MAXFLAT];
    int used = 1, pos = 1;
    Node back = {flat[0].name, {0}, 0};
    to_nest(flat, count, &pos, 1, &back, pool, &used);
    pp_node(&back, 0, 0);
    puts("");

    if (!same(&root, &back)) puts("Whoops round-trip issues");
    return 0;
}
