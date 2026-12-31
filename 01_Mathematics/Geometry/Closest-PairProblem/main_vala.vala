// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_py.py (Rosetta Code has no Vala solution); sqrt is loaded from libm.so.6 by dlopen because valac does not link libm by itself, and a small open-addressing table stands in for the dict. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
// state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y).
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);

[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn (double x);

LibmFn c_sqrt;

class Point {
    public double x;
    public double y;
    public int64 key;
    public Point (double x, double y) {
        this.x = x;
        this.y = y;
        this.key = 0;
    }
}

class Table {
    int64[] keys;
    int[] vals;
    bool[] used;
    int mask;

    public Table (int n) {
        int cap = 16;
        while (cap < 2 * n) {
            cap <<= 1;
        }
        keys = new int64[cap];
        vals = new int[cap];
        used = new bool[cap];
        mask = cap - 1;
    }

    int slot (int64 key) {
        uint64 h64 = ((uint64) key) * 0x9E3779B97F4A7C15ULL;
        int h = (int) (h64 >> 32) & mask;
        while (used[h] && keys[h] != key) {
            h = (h + 1) & mask;
        }
        return h;
    }

    public int get (int64 key, int missing) {
        int h = slot (key);
        return used[h] ? vals[h] : missing;
    }

    public void set (int64 key, int val) {
        int h = slot (key);
        used[h] = true;
        keys[h] = key;
        vals[h] = val;
    }
}

double distance (Point p1, Point p2) {
    double dx = p2.x - p1.x;
    double dy = p2.y - p1.y;
    return c_sqrt (dx * dx + dy * dy);
}

bool closest_pair (Point[] input, out Point r1, out Point r2) {
    r1 = null;
    r2 = null;
    int n = input.length;
    if (n < 2) {
        error ("2 points required");
    }
    Point[] s = new Point[n];
    for (int i = 0; i < n; i++) {
        s[i] = input[i];
    }
    double scale = 100.0;
    double dxi = 0.0;
    for (int64 j = 1; ; j++) {
        int rp = (int) (j % n);
        Point xi = s[rp];
        dxi = 2 * scale;
        for (int p = 0; p < n; p++) {
            if (p != rp) {
                double dq = distance (xi, s[p]);
                if (dq < dxi) {
                    dxi = dq;
                }
            }
        }
        double inv_b = 3 / dxi;
        int64 mx = (int64) (scale * inv_b) + 1;
        var hm = new Table (n);
        for (int ip = 0; ip < n; ip++) {
            int64 key = ((int64) (s[ip].x * inv_b)) * mx + (int64) (s[ip].y * inv_b);
            s[ip].key = key;
            hm.set (key, hm.get (key, 0) + 1);
        }
        Point[] s2 = new Point[n];
        int n2 = 0;
        int64[] nx = { -mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1 };
        for (int i = 0; i < n; i++) {
            int nn = 0;
            for (int k = 0; k < 9; k++) {
                nn += hm.get (s[i].key + nx[k], 0);
                if (nn > 1) {
                    s2[n2] = s[i];
                    n2++;
                    break;
                }
            }
        }
        if (n2 == 0) {
            break;
        }
        s = s2;
        n = n2;
    }
    double inv_b2 = 1 / dxi;
    int64 mx2 = (int64) (scale * inv_b2) + 1;
    var hm2 = new Table (n);
    int[] next = new int[n];
    for (int i = n - 1; i >= 0; i--) {  // chains in ascending index order
        int64 key = ((int64) (s[i].x * inv_b2)) * mx2 + (int64) (s[i].y * inv_b2);
        s[i].key = key;
        next[i] = hm2.get (key, -1);
        hm2.set (key, i);
    }
    double min = scale * 2;
    bool found = false;
    int64[] nx2 = { -mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1 };
    for (int ip = 0; ip < n; ip++) {
        for (int k = 0; k < 9; k++) {
            for (int iq = hm2.get (s[ip].key + nx2[k], -1); iq >= 0; iq = next[iq]) {
                if (ip != iq) {
                    double d1 = distance (s[ip], s[iq]);
                    if (d1 < min) {
                        min = d1;
                        r1 = s[ip];
                        r2 = s[iq];
                        found = true;
                    }
                }
            }
        }
    }
    return found;
}

int64 state = 1;

double coord () {
    state = state * 48271 % 2147483647;
    return (double) (state % 100000000) / 1e6;
}

void main () {
    void* m = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    c_sqrt = (LibmFn) dlsym (m, "sqrt");
    int n = 20000;
    Point[] points = new Point[n];
    for (int i = 0; i < n; i++) {
        double x = coord ();
        double y = coord ();
        points[i] = new Point (x, y);
    }
    Point p1;
    Point p2;
    if (closest_pair (points, out p1, out p2)) {
        print ("Point 1: {X: %.6f, Y: %.6f}\n", p1.x, p1.y);
        print ("Point 2: {X: %.6f, Y: %.6f}\n", p2.x, p2.y);
        print ("Distance: %.10f\n", distance (p1, p2));
    }
}
