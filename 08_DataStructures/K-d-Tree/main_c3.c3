// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

struct KdNode
{
    double[3] x;
    int left;
    int right;
}

struct Result
{
    int nearest;
    double dist_sqd;
    int nodes_visited;
}

fn double dist(KdNode* a, KdNode* b, int dim)
{
    double d = 0;
    for (int i = 0; i < dim; i++)
    {
        double t = a.x[i] - b.x[i];
        d += t * t;
    }
    return d;
}

fn void swap(KdNode[] t, int a, int b)
{
    KdNode tmp = t[a];
    t[a] = t[b];
    t[b] = tmp;
}

// quickselect: the element that belongs at the middle of [start, end) on coordinate idx
fn int find_median(KdNode[] t, int start, int end, int idx)
{
    if (end <= start) return -1;
    if (end == start + 1) return start;

    int md = start + (end - start) / 2;
    while (true)
    {
        double pivot = t[md].x[idx];

        swap(t, md, end - 1);
        int store = start;
        for (int p = start; p < end; p++)
        {
            if (t[p].x[idx] < pivot)
            {
                if (p != store) swap(t, p, store);
                store++;
            }
        }
        swap(t, store, end - 1);

        // median has duplicate values
        if (t[store].x[idx] == t[md].x[idx]) return md;

        if (store > md)
        {
            end = store;
        }
        else
        {
            start = store;
        }
    }
}

fn int make_tree(KdNode[] t, int start, int end, int i, int dim)
{
    if (end <= start) return -1;

    int n = find_median(t, start, end, i);
    if (n >= 0)
    {
        i = (i + 1) % dim;
        t[n].left = make_tree(t, start, n, i, dim);
        t[n].right = make_tree(t, n + 1, end, i, dim);
    }
    return n;
}

// Moore's table 6.4: nearest node, its squared distance and the nodes visited (1.0e308 stands for infinity)
fn Result nn(KdNode[] t, int kd, KdNode* target, int s, int dim, double max_dist_sqd)
{
    if (kd < 0) return { -1, 1.0e308, 0 };

    int nodes_visited = 1;
    int nearer = t[kd].right;
    int further = t[kd].left;
    if (target.x[s] <= t[kd].x[s])
    {
        nearer = t[kd].left;
        further = t[kd].right;
    }
    int s2 = (s + 1) % dim;
    Result r = nn(t, nearer, target, s2, dim, max_dist_sqd);
    nodes_visited += r.nodes_visited;

    double m = max_dist_sqd;
    if (r.dist_sqd < m) m = r.dist_sqd;
    double d = t[kd].x[s] - target.x[s];
    d *= d;
    if (d > m)
    {
        r.nodes_visited = nodes_visited;
        return r;
    }
    d = dist(&t[kd], target, dim);
    if (d < r.dist_sqd)
    {
        r.nearest = kd;
        r.dist_sqd = d;
        m = d;
    }
    Result u = nn(t, further, target, s2, dim, m);
    nodes_visited += u.nodes_visited;
    if (u.dist_sqd < r.dist_sqd)
    {
        r.nearest = u.nearest;
        r.dist_sqd = u.dist_sqd;
    }
    r.nodes_visited = nodes_visited;
    return r;
}

// minstd generator (start 1), so every language gets the same points
long state = 1;

fn double rand1()
{
    state = state * 48271 % 2147483647;
    return (double)state / 2147483647.0;
}

fn void print_pt(String label, double[3]* x, int dim)
{
    io::printf("%s[", label);
    for (int i = 0; i < dim; i++)
    {
        if (i > 0) io::printf(", ");
        io::printf("%.6f", (*x)[i]);
    }
    io::printfn("]");
}

fn void show_nearest(String heading, KdNode[] t, int root, KdNode* target, int dim)
{
    Result r = nn(t, root, target, 0, dim, 1.0e308);
    io::printfn("%s:", heading);
    print_pt("Point:            ", &target.x, dim);
    print_pt("Nearest neighbor: ", &t[r.nearest].x, dim);
    io::printfn("Distance:         %.6f", math::sqrt(r.dist_sqd));
    io::printfn("Nodes visited:    %d", r.nodes_visited);
    io::printn();
}

KdNode[1000] cloud;

fn void main()
{
    KdNode[6] wp = {
        { { 2, 3, 0 }, -1, -1 }, { { 5, 4, 0 }, -1, -1 }, { { 9, 6, 0 }, -1, -1 },
        { { 4, 7, 0 }, -1, -1 }, { { 8, 1, 0 }, -1, -1 }, { { 7, 2, 0 }, -1, -1 }
    };
    KdNode test_node = { { 9, 2, 0 }, -1, -1 };

    int root = make_tree(&wp, 0, 6, 0, 2);
    show_nearest("Wikipedia example data", &wp, root, &test_node, 2);

    for (int i = 0; i < 1000; i++)
    {
        for (int j = 0; j < 3; j++)
        {
            cloud[i].x[j] = rand1();
        }
        cloud[i].left = -1;
        cloud[i].right = -1;
    }
    root = make_tree(&cloud, 0, 1000, 0, 3);
    for (int j = 0; j < 3; j++)
    {
        test_node.x[j] = rand1();
    }
    show_nearest("k-d tree with 1000 random 3D points", &cloud, root, &test_node, 3);
}
