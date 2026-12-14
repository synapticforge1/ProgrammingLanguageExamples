// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Point : Object {
    public double[] c;

    public Point (double[] c) {
        this.c = c;
    }

    // Square of the euclidean distance.
    public double sqd (Point q) {
        double sum = 0;
        for (int i = 0; i < c.length; i++) {
            double d = c[i] - q.c[i];
            sum += d * d;
        }
        return sum;
    }

    public string fmt () {
        var sb = new StringBuilder ("[");
        for (int i = 0; i < c.length; i++) {
            if (i > 0) {
                sb.append (", ");
            }
            sb.append ("%.6f".printf (c[i]));
        }
        sb.append ("]");
        return sb.str;
    }
}


class KdNode : Object {
    public Point dom_elt;
    public int split;
    public KdNode? left;
    public KdNode? right;

    public KdNode (Point dom_elt, int split, KdNode? left, KdNode? right) {
        this.dom_elt = dom_elt;
        this.split = split;
        this.left = left;
        this.right = right;
    }
}

class Result : Object {
    public Point? nearest;
    public double dist_sqd;
    public int nodes_visited;

    public Result (Point? nearest, double dist_sqd, int nodes_visited) {
        this.nearest = nearest;
        this.dist_sqd = dist_sqd;
        this.nodes_visited = nodes_visited;
    }
}

// Stable insertion sort of the points on one coordinate.
void sort_points (Point[] pts, int split) {
    for (int i = 1; i < pts.length; i++) {
        Point x = pts[i];
        int j = i - 1;
        while (j >= 0 && pts[j].c[split] > x.c[split]) {
            pts[j + 1] = pts[j];
            j--;
        }
        pts[j + 1] = x;
    }
}

// Construct the tree: median of the sorted points, then the largest index with the median value.
KdNode? nk2 (Point[] exset, int split) {
    if (exset.length == 0) {
        return null;
    }
    sort_points (exset, split);
    int m = exset.length / 2;
    Point d = exset[m];
    while (m + 1 < exset.length && exset[m + 1].c[split] == d.c[split]) {
        m++;
    }
    int s2 = split + 1;
    if (s2 == d.c.length) {
        s2 = 0;
    }
    Point[] lo = exset[0:m];
    Point[] hi = exset[m + 1:exset.length];
    return new KdNode (d, split, nk2 (lo, s2), nk2 (hi, s2));
}

// Moore's table 6.4, with a count of the nodes visited.
Result nn (KdNode? kd, Point target, double max_dist_sqd) {
    if (kd == null) {
        return new Result (null, double.INFINITY, 0);
    }
    int nodes_visited = 1;
    int s = kd.split;
    Point pivot = kd.dom_elt;
    bool target_in_left = target.c[s] <= pivot.c[s];
    KdNode? nearer_kd = target_in_left ? kd.left : kd.right;
    KdNode? further_kd = target_in_left ? kd.right : kd.left;

    Result r = nn (nearer_kd, target, max_dist_sqd);
    Point? nearest = r.nearest;
    double dist_sqd = r.dist_sqd;
    nodes_visited += r.nodes_visited;

    double max_d = dist_sqd < max_dist_sqd ? dist_sqd : max_dist_sqd;
    double d = pivot.c[s] - target.c[s];
    d *= d;
    if (d > max_d) {
        return new Result (nearest, dist_sqd, nodes_visited);
    }
    d = pivot.sqd (target);
    if (d < dist_sqd) {
        nearest = pivot;
        dist_sqd = d;
        max_d = dist_sqd;
    }
    Result t = nn (further_kd, target, max_d);
    nodes_visited += t.nodes_visited;
    if (t.dist_sqd < dist_sqd) {
        nearest = t.nearest;
        dist_sqd = t.dist_sqd;
    }
    return new Result (nearest, dist_sqd, nodes_visited);
}

// minstd generator (start 1), so every language gets the same points
int64 state = 1;

double random_value () {
    state = state * 48271 % 2147483647;
    return (double) state / 2147483647.0;
}

Point random_pt (int dim) {
    double[] c = new double[dim];
    for (int i = 0; i < dim; i++) {
        c[i] = random_value ();
    }
    return new Point (c);
}

// valac links no libm here, so sqrt is Newton's method (accurate to the last bit or two, far finer than the 6 decimals printed).
double sqrt_newton (double v) {
    if (v <= 0) {
        return 0;
    }
    double x = v > 1 ? v : 1.0;
    for (int i = 0; i < 100; i++) {
        x = 0.5 * (x + v / x);
    }
    return x;
}

void show_nearest (string heading, KdNode? root, Point p) {
    Result r = nn (root, p, double.INFINITY);
    print ("%s:\n", heading);
    print ("Point:            %s\n", p.fmt ());
    print ("Nearest neighbor: %s\n", r.nearest.fmt ());
    print ("Distance:         %.6f\n", sqrt_newton (r.dist_sqd));
    print ("Nodes visited:    %d\n\n", r.nodes_visited);
}

void main () {
    Point[] wp = {
        new Point ({ 2, 3 }), new Point ({ 5, 4 }), new Point ({ 9, 6 }),
        new Point ({ 4, 7 }), new Point ({ 8, 1 }), new Point ({ 7, 2 })
    };
    show_nearest ("Wikipedia example data", nk2 (wp, 0), new Point ({ 9, 2 }));

    Point[] pts = new Point[1000];
    for (int i = 0; i < 1000; i++) {
        pts[i] = random_pt (3);
    }
    KdNode? root = nk2 (pts, 0);
    show_nearest ("k-d tree with 1000 random 3D points", root, random_pt (3));
}
