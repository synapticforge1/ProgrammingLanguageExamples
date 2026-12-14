// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The tree is built as in the RC solution (quickselect median). The search is Moore's table 6.4, as in main_py.py,
// so that the visited-node count is the same in every language (the RC search counts nodes differently).
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define MAX_DIM 3
struct kd_node_t{
    double x[MAX_DIM];
    struct kd_node_t *left, *right;
};

static double
dist(const struct kd_node_t *a, const struct kd_node_t *b, int dim)
{
    double t, d = 0;
    int i;
    for (i = 0; i < dim; i++) {
        t = a->x[i] - b->x[i];
        d += t * t;
    }
    return d;
}
static void swap(struct kd_node_t *x, struct kd_node_t *y) {
    double tmp[MAX_DIM];
    memcpy(tmp,  x->x, sizeof(tmp));
    memcpy(x->x, y->x, sizeof(tmp));
    memcpy(y->x, tmp,  sizeof(tmp));
}


/* see quickselect method */
static struct kd_node_t*
find_median(struct kd_node_t *start, struct kd_node_t *end, int idx)
{
    if (end <= start) return NULL;
    if (end == start + 1)
        return start;

    struct kd_node_t *p, *store, *md = start + (end - start) / 2;
    double pivot;
    while (1) {
        pivot = md->x[idx];

        swap(md, end - 1);
        for (store = p = start; p < end; p++) {
            if (p->x[idx] < pivot) {
                if (p != store)
                    swap(p, store);
                store++;
            }
        }
        swap(store, end - 1);

        /* median has duplicate values */
        if (store->x[idx] == md->x[idx])
            return md;

        if (store > md) end = store;
        else        start = store;
    }
}

static struct kd_node_t*
make_tree(struct kd_node_t *t, int len, int i, int dim)
{
    struct kd_node_t *n;

    if (!len) return 0;

    if ((n = find_median(t, t + len, i))) {
        i = (i + 1) % dim;
        n->left  = make_tree(t, n - t, i, dim);
        n->right = make_tree(n + 1, t + len - (n + 1), i, dim);
    }
    return n;
}

struct result {
    const struct kd_node_t *nearest;
    double dist_sqd;
    int nodes_visited;
};

/* Moore's table 6.4: returns the nearest node, its squared distance and the nodes visited */
static struct result
nn(const struct kd_node_t *kd, const struct kd_node_t *target, int s, int dim, double max_dist_sqd)
{
    struct result r = {NULL, INFINITY, 0}, t;
    const struct kd_node_t *nearer, *further;
    double d, m;
    int nodes_visited = 1;

    if (!kd) return r;
    if (target->x[s] <= kd->x[s]) { nearer = kd->left; further = kd->right; }
    else                          { nearer = kd->right; further = kd->left; }
    r = nn(nearer, target, (s + 1) % dim, dim, max_dist_sqd);
    nodes_visited += r.nodes_visited;

    m = r.dist_sqd < max_dist_sqd ? r.dist_sqd : max_dist_sqd;
    d = kd->x[s] - target->x[s];
    d *= d;
    if (d > m) {
        r.nodes_visited = nodes_visited;
        return r;
    }
    d = dist(kd, target, dim);
    if (d < r.dist_sqd) {
        r.nearest = kd;
        r.dist_sqd = d;
        m = d;
    }
    t = nn(further, target, (s + 1) % dim, dim, m);
    nodes_visited += t.nodes_visited;
    if (t.dist_sqd < r.dist_sqd) {
        r.nearest = t.nearest;
        r.dist_sqd = t.dist_sqd;
    }
    r.nodes_visited = nodes_visited;
    return r;
}

/* minstd generator (start 1), so every language gets the same points */
static long long state = 1;
static double rand1(void)
{
    state = state * 48271 % 2147483647;
    return (double)state / 2147483647.0;
}

static void print_pt(const char *label, const double *x, int dim)
{
    int i;
    printf("%s[", label);
    for (i = 0; i < dim; i++)
        printf(i ? ", %.6f" : "%.6f", x[i]);
    printf("]\n");
}

static void show_nearest(const char *heading, const struct kd_node_t *root, const struct kd_node_t *target, int dim)
{
    struct result r = nn(root, target, 0, dim, INFINITY);
    printf("%s:\n", heading);
    print_pt("Point:            ", target->x, dim);
    print_pt("Nearest neighbor: ", r.nearest->x, dim);
    printf("Distance:         %.6f\n", sqrt(r.dist_sqd));
    printf("Nodes visited:    %d\n\n", r.nodes_visited);
}

#define N 1000
int main(void)
{
    int i, j;
    struct kd_node_t wp[] = {
        {{2, 3}}, {{5, 4}}, {{9, 6}}, {{4, 7}}, {{8, 1}}, {{7, 2}}
    };
    struct kd_node_t testNode = {{9, 2}};
    struct kd_node_t *root, *cloud;

    root = make_tree(wp, sizeof(wp) / sizeof(wp[1]), 0, 2);
    show_nearest("Wikipedia example data", root, &testNode, 2);

    cloud = (struct kd_node_t*) calloc(N, sizeof(struct kd_node_t));
    for (i = 0; i < N; i++)
        for (j = 0; j < 3; j++)
            cloud[i].x[j] = rand1();
    root = make_tree(cloud, N, 0, 3);
    for (j = 0; j < 3; j++)
        testNode.x[j] = rand1();
    show_nearest("k-d tree with 1000 random 3D points", root, &testNode, 3);
    free(cloud);
    return 0;
}
