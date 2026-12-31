// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points (x, y, z in one flat array) and a list of quad faces (four indexes each), as in the Python and Go solutions; no math functions are needed, so libm is not linked.

class Mesh {
    public double[] p;
    public int[] f;
    public int np;
    public int nf;
}

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number; zero prints as 0.0
string fmt (double x) {
    if (x == 0.0) {
        return "0.0";
    }
    string s = "%.14g".printf (x);
    if (!s.contains (".") && !s.contains ("e")) {
        s += ".0";
    }
    return s;
}

int imin (int a, int b) {
    return a < b ? a : b;
}

int imax (int a, int b) {
    return a < b ? b : a;
}

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
Mesh subdivide (Mesh m) {
    int np = m.np;
    int nf = m.nf;

    // face point: average of the face's points
    double[] fp = new double[3 * nf];
    for (int f = 0; f < nf; f++) {
        for (int j = 0; j < 3; j++) {
            double s = 0.0;
            for (int k = 0; k < 4; k++) {
                s += m.p[3 * m.f[4 * f + k] + j];
            }
            fp[3 * f + j] = s / 4;
        }
    }

    // edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
    int[] keys = new int[4 * nf];
    int nk = 0;
    for (int f = 0; f < nf; f++) {
        for (int k = 0; k < 4; k++) {
            int a = m.f[4 * f + k];
            int b = m.f[4 * f + (k + 1) % 4];
            keys[nk] = (imin (a, b) * 1000 + imax (a, b)) * 1000 + f;
            nk++;
        }
    }
    for (int x = 1; x < nk; x++) {
        int key = keys[x];
        int y = x - 1;
        while (y >= 0 && keys[y] > key) {
            keys[y + 1] = keys[y];
            y--;
        }
        keys[y + 1] = key;
    }
    int[] elo = new int[nk];
    int[] ehi = new int[nk];
    double[] ec = new double[3 * nk];
    double[] ep = new double[3 * nk];
    int ne = 0;
    int i = 0;
    while (i < nk) {
        int lo = keys[i] / 1000000;
        int hi = keys[i] / 1000 % 1000;
        int f1 = keys[i] % 1000;
        int f2 = f1;
        if (i + 1 < nk && keys[i + 1] / 1000 == keys[i] / 1000) {
            f2 = keys[i + 1] % 1000;
            i += 2;
        } else {
            i += 1;
        }
        elo[ne] = lo;
        ehi[ne] = hi;
        for (int j = 0; j < 3; j++) {
            double s = m.p[3 * lo + j] + m.p[3 * hi + j];
            ec[3 * ne + j] = s / 2;
            double t = fp[3 * f1 + j] + fp[3 * f2 + j];
            double cfp = t / 2;
            double u = ec[3 * ne + j] + cfp;
            ep[3 * ne + j] = u / 2;
        }
        ne++;
    }

    // sums of the face points and of the edge centers around each point
    double[] tf = new double[3 * np];
    double[] te = new double[3 * np];
    int[] cf = new int[np];
    int[] ce = new int[np];
    for (int f = 0; f < nf; f++) {
        for (int k = 0; k < 4; k++) {
            int v = m.f[4 * f + k];
            for (int j = 0; j < 3; j++) {
                tf[3 * v + j] = tf[3 * v + j] + fp[3 * f + j];
            }
            cf[v]++;
        }
    }
    for (int e = 0; e < ne; e++) {
        for (int w = 0; w < 2; w++) {
            int v = w == 0 ? elo[e] : ehi[e];
            for (int j = 0; j < 3; j++) {
                te[3 * v + j] = te[3 * v + j] + ec[3 * e + j];
            }
            ce[v]++;
        }
    }

    // new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
    var o = new Mesh ();
    o.np = np + nf + ne;
    o.nf = 4 * nf;
    o.p = new double[3 * o.np];
    o.f = new int[4 * o.nf];
    for (int v = 0; v < np; v++) {
        double n = (double) cf[v];
        double m1 = (n - 3.0) / n;
        double m2 = 1.0 / n;
        double m3 = 2.0 / n;
        for (int j = 0; j < 3; j++) {
            double afp = tf[3 * v + j] / cf[v];
            double ame = te[3 * v + j] / ce[v];
            double p1 = m.p[3 * v + j] * m1;
            double p2 = afp * m2;
            double p3 = ame * m3;
            double p4 = p1 + p2;
            o.p[3 * v + j] = p4 + p3;
        }
    }
    for (int f = 0; f < nf; f++) {
        for (int j = 0; j < 3; j++) {
            o.p[3 * (np + f) + j] = fp[3 * f + j];
        }
    }
    for (int e = 0; e < ne; e++) {
        for (int j = 0; j < 3; j++) {
            o.p[3 * (np + nf + e) + j] = ep[3 * e + j];
        }
    }

    // each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
    for (int f = 0; f < nf; f++) {
        int[] q = new int[4];
        int[] ed = new int[4];
        for (int k = 0; k < 4; k++) {
            int a = m.f[4 * f + k];
            int b = m.f[4 * f + (k + 1) % 4];
            int lo = imin (a, b);
            int hi = imax (a, b);
            q[k] = a;
            ed[k] = -1;
            for (int e = 0; e < ne; e++) {
                if (elo[e] == lo && ehi[e] == hi) {
                    ed[k] = np + nf + e;
                    break;
                }
            }
        }
        for (int k = 0; k < 4; k++) {
            o.f[4 * (4 * f + k) + 0] = q[k];
            o.f[4 * (4 * f + k) + 1] = ed[k];
            o.f[4 * (4 * f + k) + 2] = np + f;
            o.f[4 * (4 * f + k) + 3] = ed[(k + 3) % 4];
        }
    }
    return o;
}

void main () {
    var m = new Mesh ();
    m.p = {
        -1.0, 1.0, 1.0, -1.0, -1.0, 1.0, 1.0, -1.0, 1.0, 1.0, 1.0, 1.0,
        1.0, -1.0, -1.0, 1.0, 1.0, -1.0, -1.0, -1.0, -1.0, -1.0, 1.0, -1.0
    };
    m.f = {
        0, 1, 2, 3, 3, 2, 4, 5, 5, 4, 6, 7, 7, 0, 3, 5, 7, 6, 1, 0, 6, 1, 2, 4
    };
    m.np = 8;
    m.nf = 6;
    var sb = new StringBuilder ();
    sb.append ("Catmull-Clark subdivision of a cube, 2 iterations\n");
    for (int it = 1; it <= 2; it++) {
        m = subdivide (m);
        sb.append ("iteration %d: %d points, %d faces\n".printf (it, m.np, m.nf));
    }
    sb.append ("points\n");
    for (int i = 0; i < m.np; i++) {
        sb.append ("%d %s %s %s\n".printf (i, fmt (m.p[3 * i]), fmt (m.p[3 * i + 1]), fmt (m.p[3 * i + 2])));
    }
    sb.append ("faces\n");
    for (int i = 0; i < m.nf; i++) {
        sb.append ("%d %d %d %d %d\n".printf (i, m.f[4 * i], m.f[4 * i + 1], m.f[4 * i + 2], m.f[4 * i + 3]));
    }
    print ("%s", sb.str);
}
