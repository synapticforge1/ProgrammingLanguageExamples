// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Transliterated from main_py.py (Rosetta Code has no C solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by fmt().
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct Node {
    int leaf, val;
    struct Node **kids;
    int n, cap;
} Node;

static Node *mk(int leaf, int val) {
    Node *p = calloc(1, sizeof *p);
    p->leaf = leaf;
    p->val = val;
    return p;
}

static void add(Node *p, Node *c) {
    if (p->n == p->cap) {
        p->cap = p->cap ? p->cap * 2 : 4;
        p->kids = realloc(p->kids, p->cap * sizeof(Node *));
    }
    p->kids[p->n++] = c;
}

// Python's to_tree: returns the index reached; *out is the list built.
static int to_tree(const int *x, int len, int index, int depth, Node **out) {
    Node *so_far = mk(0, 0);
    while (index < len) {
        int this_ = x[index];
        if (this_ == depth) {
            add(so_far, mk(1, this_));
        } else if (this_ > depth) {
            Node *deeper;
            index = to_tree(x, len, index, depth + 1, &deeper);
            add(so_far, deeper);
        } else {
            index -= 1;
            break;
        }
        index += 1;
    }
    *out = so_far;
    return index;
}

static int rep(const Node *n, char *b) {
    if (n->leaf) return sprintf(b, "%d", n->val);
    int k = 0;
    b[k++] = '[';
    for (int i = 0; i < n->n; i++) {
        if (i) { b[k++] = ','; b[k++] = ' '; }
        k += rep(n->kids[i], b + k);
    }
    b[k++] = ']';
    b[k] = 0;
    return k;
}

// pprint's _format with width 9
static void fmt(const Node *n, int indent, int allow, char *out) {
    char r[256];
    int len = rep(n, r);
    if (n->leaf || n->n == 0 || len <= 9 - indent - allow) {
        strcat(out, r);
        return;
    }
    strcat(out, "[");
    for (int i = 0; i < n->n; i++) {
        if (i) {
            strcat(out, ",\n");
            for (int j = 0; j < indent + 1; j++) strcat(out, " ");
        }
        fmt(n->kids[i], indent + 1, i == n->n - 1 ? allow + 1 : 1, out);
    }
    strcat(out, "]");
}

int main(void) {
    int e0[] = {0};
    int e1[] = {1, 2, 4};
    int e2[] = {3, 1, 3, 1};
    int e3[] = {1, 2, 3, 1};
    int e4[] = {3, 2, 1, 3};
    int e5[] = {3, 3, 3, 1, 1, 3, 3, 3};
    const int *ex[] = {e0, e1, e2, e3, e4, e5};
    int lens[] = {0, 3, 4, 4, 4, 8};
    for (int t = 0; t < 6; t++) {
        Node *flat = mk(0, 0);
        for (int i = 0; i < lens[t]; i++) add(flat, mk(1, ex[t][i]));
        Node *nest;
        to_tree(ex[t], lens[t], 0, 1, &nest);
        char a[256], b[256], text[1024] = "";
        rep(flat, a);
        rep(nest, b);
        printf("%s NESTS TO: %s\n", a, b);
        fmt(nest, 0, 0, text);
        printf(" OR ");
        for (char *p = text; *p; p++) {
            if (*p == '\n') printf("\n    ");
            else putchar(*p);
        }
        printf("\n\n");
    }
    return 0;
}
