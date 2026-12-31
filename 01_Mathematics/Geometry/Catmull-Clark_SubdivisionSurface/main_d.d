// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.
import std.stdio, std.algorithm, std.format, std.string, std.array;

// %.14g (14 significant digits, ties to even, D74), plus ".0" on a whole number (Python's repr); zero prints as 0.0
string fmt(double x) {
    if (x == 0) return "0.0";
    auto s = format("%.14g", x);
    return (s.indexOf('.') < 0 && s.indexOf('e') < 0) ? s ~ ".0" : s;
}

struct Mesh {
    double[][] p;
    int[][] f;
}

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
Mesh subdivide(Mesh m) {
    int np = cast(int) m.p.length;
    int nf = cast(int) m.f.length;

    // face point: average of the face's points
    auto fp = new double[][](nf, 3);
    foreach (f; 0 .. nf)
        foreach (j; 0 .. 3) {
            double s = 0.0;
            foreach (k; 0 .. 4) s += m.p[m.f[f][k]][j];
            fp[f][j] = s / 4;
        }

    // edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
    int[] keys;
    foreach (f; 0 .. nf)
        foreach (k; 0 .. 4) {
            int a = m.f[f][k], b = m.f[f][(k + 1) % 4];
            keys ~= (min(a, b) * 1000 + max(a, b)) * 1000 + f;
        }
    keys.sort();
    int[] elo, ehi;
    double[][] ec, ep;
    size_t i = 0;
    while (i < keys.length) {
        int lo = keys[i] / 1000000;
        int hi = keys[i] / 1000 % 1000;
        int f1 = keys[i] % 1000;
        int f2 = f1;
        if (i + 1 < keys.length && keys[i + 1] / 1000 == keys[i] / 1000) {
            f2 = keys[i + 1] % 1000;
            i += 2;
        } else {
            i += 1;
        }
        auto c = new double[3];
        auto p = new double[3];
        foreach (j; 0 .. 3) {
            double s = m.p[lo][j] + m.p[hi][j];
            c[j] = s / 2;
            double t = fp[f1][j] + fp[f2][j];
            double cfp = t / 2;
            double u = c[j] + cfp;
            p[j] = u / 2;
        }
        elo ~= lo;
        ehi ~= hi;
        ec ~= c;
        ep ~= p;
    }
    int ne = cast(int) elo.length;

    // sums of the face points and of the edge centers around each point
    auto tf = new double[][](np, 3);
    auto te = new double[][](np, 3);
    foreach (v; 0 .. np) { tf[v][] = 0.0; te[v][] = 0.0; }
    auto cf = new int[np];
    auto ce = new int[np];
    foreach (f; 0 .. nf)
        foreach (k; 0 .. 4) {
            int v = m.f[f][k];
            foreach (j; 0 .. 3) tf[v][j] = tf[v][j] + fp[f][j];
            cf[v]++;
        }
    foreach (e; 0 .. ne)
        foreach (v; [elo[e], ehi[e]]) {
            foreach (j; 0 .. 3) te[v][j] = te[v][j] + ec[e][j];
            ce[v]++;
        }

    // new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
    Mesh o;
    foreach (v; 0 .. np) {
        double n = cf[v];
        double m1 = (n - 3.0) / n;
        double m2 = 1.0 / n;
        double m3 = 2.0 / n;
        auto q = new double[3];
        foreach (j; 0 .. 3) {
            double afp = tf[v][j] / cf[v];
            double ame = te[v][j] / ce[v];
            double p1 = m.p[v][j] * m1;
            double p2 = afp * m2;
            double p3 = ame * m3;
            double p4 = p1 + p2;
            q[j] = p4 + p3;
        }
        o.p ~= q;
    }
    foreach (f; 0 .. nf) o.p ~= fp[f];
    foreach (e; 0 .. ne) o.p ~= ep[e];

    // each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
    foreach (f; 0 .. nf) {
        int[4] q, ed;
        foreach (k; 0 .. 4) {
            int a = m.f[f][k], b = m.f[f][(k + 1) % 4];
            int lo = min(a, b), hi = max(a, b);
            q[k] = a;
            ed[k] = -1;
            foreach (e; 0 .. ne)
                if (elo[e] == lo && ehi[e] == hi) { ed[k] = np + nf + e; break; }
        }
        foreach (k; 0 .. 4)
            o.f ~= [q[k], ed[k], np + f, ed[(k + 3) % 4]];
    }
    return o;
}

void main() {
    Mesh m;
    m.p = [
        [-1.0, 1.0, 1.0], [-1.0, -1.0, 1.0], [1.0, -1.0, 1.0], [1.0, 1.0, 1.0],
        [1.0, -1.0, -1.0], [1.0, 1.0, -1.0], [-1.0, -1.0, -1.0], [-1.0, 1.0, -1.0]
    ];
    m.f = [
        [0, 1, 2, 3], [3, 2, 4, 5], [5, 4, 6, 7], [7, 0, 3, 5], [7, 6, 1, 0], [6, 1, 2, 4]
    ];
    writeln("Catmull-Clark subdivision of a cube, 2 iterations");
    foreach (it; 1 .. 3) {
        m = subdivide(m);
        writeln("iteration ", it, ": ", m.p.length, " points, ", m.f.length, " faces");
    }
    writeln("points");
    foreach (i, p; m.p)
        writeln(i, " ", fmt(p[0]), " ", fmt(p[1]), " ", fmt(p[2]));
    writeln("faces");
    foreach (i, f; m.f)
        writeln(i, " ", f[0], " ", f[1], " ", f[2], " ", f[3]);
}
