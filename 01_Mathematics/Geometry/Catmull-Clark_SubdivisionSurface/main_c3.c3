// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points (x, y, z in one flat array) and a list of quad faces (four indexes each), as in the Python and Go solutions.
import std::io;

const int MAXP = 128;
const int MAXF = 128;
const int MAXE = 256;

struct Mesh
{
    double[MAXP * 3] p;
    int[MAXF * 4] f;
    int np;
    int nf;
}

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number; zero prints as 0.0
fn String fmt(double x)
{
    if (x == 0.0) return "0.0";
    String s = string::tformat("%.14g", x);
    foreach (c : s)
    {
        if (c == '.' || c == 'e') return s;
    }
    return string::tformat("%s.0", s);
}

fn int imin(int a, int b) => a < b ? a : b;
fn int imax(int a, int b) => a < b ? b : a;

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
fn void subdivide(Mesh* m, Mesh* o)
{
    int np = m.np;
    int nf = m.nf;
    double[MAXF * 3] fp;
    int[4 * MAXF] keys;
    int[MAXE] elo;
    int[MAXE] ehi;
    double[MAXE * 3] ec;
    double[MAXE * 3] ep;
    double[MAXP * 3] tf;
    double[MAXP * 3] te;
    int[MAXP] cf;
    int[MAXP] ce;
    int nk = 0;
    int ne = 0;

    // face point: average of the face's points
    for (int f = 0; f < nf; f++)
    {
        for (int j = 0; j < 3; j++)
        {
            double s = 0.0;
            for (int k = 0; k < 4; k++) s += m.p[3 * m.f[4 * f + k] + j];
            fp[3 * f + j] = s / 4;
        }
    }

    // edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
    for (int f = 0; f < nf; f++)
    {
        for (int k = 0; k < 4; k++)
        {
            int a = m.f[4 * f + k];
            int b = m.f[4 * f + (k + 1) % 4];
            keys[nk] = (imin(a, b) * 1000 + imax(a, b)) * 1000 + f;
            nk++;
        }
    }
    for (int x = 1; x < nk; x++)
    {
        int key = keys[x];
        int y = x - 1;
        while (y >= 0 && keys[y] > key)
        {
            keys[y + 1] = keys[y];
            y--;
        }
        keys[y + 1] = key;
    }
    int i = 0;
    while (i < nk)
    {
        int lo = keys[i] / 1000000;
        int hi = keys[i] / 1000 % 1000;
        int f1 = keys[i] % 1000;
        int f2 = f1;
        if (i + 1 < nk && keys[i + 1] / 1000 == keys[i] / 1000)
        {
            f2 = keys[i + 1] % 1000;
            i += 2;
        }
        else
        {
            i += 1;
        }
        elo[ne] = lo;
        ehi[ne] = hi;
        for (int j = 0; j < 3; j++)
        {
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
    for (int f = 0; f < nf; f++)
    {
        for (int k = 0; k < 4; k++)
        {
            int v = m.f[4 * f + k];
            for (int j = 0; j < 3; j++) tf[3 * v + j] = tf[3 * v + j] + fp[3 * f + j];
            cf[v]++;
        }
    }
    for (int e = 0; e < ne; e++)
    {
        for (int w = 0; w < 2; w++)
        {
            int v = w == 0 ? elo[e] : ehi[e];
            for (int j = 0; j < 3; j++) te[3 * v + j] = te[3 * v + j] + ec[3 * e + j];
            ce[v]++;
        }
    }

    // new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
    for (int v = 0; v < np; v++)
    {
        double n = (double)cf[v];
        double m1 = (n - 3.0) / n;
        double m2 = 1.0 / n;
        double m3 = 2.0 / n;
        for (int j = 0; j < 3; j++)
        {
            double afp = tf[3 * v + j] / (double)cf[v];
            double ame = te[3 * v + j] / (double)ce[v];
            double p1 = m.p[3 * v + j] * m1;
            double p2 = afp * m2;
            double p3 = ame * m3;
            double p4 = p1 + p2;
            o.p[3 * v + j] = p4 + p3;
        }
    }
    for (int f = 0; f < nf; f++)
    {
        for (int j = 0; j < 3; j++) o.p[3 * (np + f) + j] = fp[3 * f + j];
    }
    for (int e = 0; e < ne; e++)
    {
        for (int j = 0; j < 3; j++) o.p[3 * (np + nf + e) + j] = ep[3 * e + j];
    }
    o.np = np + nf + ne;

    // each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
    for (int f = 0; f < nf; f++)
    {
        int[4] q;
        int[4] ed;
        for (int k = 0; k < 4; k++)
        {
            int a = m.f[4 * f + k];
            int b = m.f[4 * f + (k + 1) % 4];
            int lo = imin(a, b);
            int hi = imax(a, b);
            q[k] = a;
            ed[k] = -1;
            for (int e = 0; e < ne; e++)
            {
                if (elo[e] == lo && ehi[e] == hi)
                {
                    ed[k] = np + nf + e;
                    break;
                }
            }
        }
        for (int k = 0; k < 4; k++)
        {
            o.f[4 * (4 * f + k) + 0] = q[k];
            o.f[4 * (4 * f + k) + 1] = ed[k];
            o.f[4 * (4 * f + k) + 2] = np + f;
            o.f[4 * (4 * f + k) + 3] = ed[(k + 3) % 4];
        }
    }
    o.nf = 4 * nf;
}

Mesh ma;
Mesh mb;

fn void main()
{
    double[24] cube = {
        -1.0, 1.0, 1.0, -1.0, -1.0, 1.0, 1.0, -1.0, 1.0, 1.0, 1.0, 1.0,
        1.0, -1.0, -1.0, 1.0, 1.0, -1.0, -1.0, -1.0, -1.0, -1.0, 1.0, -1.0
    };
    int[24] quads = {
        0, 1, 2, 3, 3, 2, 4, 5, 5, 4, 6, 7, 7, 0, 3, 5, 7, 6, 1, 0, 6, 1, 2, 4
    };
    for (int i = 0; i < 24; i++)
    {
        ma.p[i] = cube[i];
        ma.f[i] = quads[i];
    }
    ma.np = 8;
    ma.nf = 6;
    Mesh* cur = &ma;
    Mesh* nxt = &mb;

    io::printn("Catmull-Clark subdivision of a cube, 2 iterations");
    for (int it = 1; it <= 2; it++)
    {
        subdivide(cur, nxt);
        Mesh* t = cur;
        cur = nxt;
        nxt = t;
        io::printfn("iteration %d: %d points, %d faces", it, cur.np, cur.nf);
    }
    io::printn("points");
    for (int i = 0; i < cur.np; i++)
    {
        io::printfn("%d %s %s %s", i, fmt(cur.p[3 * i]), fmt(cur.p[3 * i + 1]), fmt(cur.p[3 * i + 2]));
    }
    io::printn("faces");
    for (int i = 0; i < cur.nf; i++)
    {
        io::printfn("%d %d %d %d %d", i, cur.f[4 * i], cur.f[4 * i + 1], cur.f[4 * i + 2], cur.f[4 * i + 3]);
    }
}
