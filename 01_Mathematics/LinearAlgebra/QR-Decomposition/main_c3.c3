// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

const int MAXN = 11;

struct Mat
{
    int r;
    int c;
    double[MAXN * MAXN] d;
}

fn Mat zeros(int r, int c)
{
    Mat m;
    m.r = r;
    m.c = c;
    return m;
}

fn double Mat.at(&self, int i, int j) => self.d[i * self.c + j];

fn void Mat.set(&self, int i, int j, double v)
{
    self.d[i * self.c + j] = v;
}

fn Mat eye(int n)
{
    Mat a = zeros(n, n);
    for (int i = 0; i < n; i++)
    {
        a.set(i, i, 1.0);
    }
    return a;
}

fn Mat matmul(Mat* a, Mat* b)
{
    Mat m = zeros(a.r, b.c);
    for (int i = 0; i < a.r; i++)
    {
        for (int j = 0; j < b.c; j++)
        {
            for (int k = 0; k < b.r; k++)
            {
                m.set(i, j, m.at(i, j) + a.at(i, k) * b.at(k, j));
            }
        }
    }
    return m;
}

// H = I - 2/(v^T v) v v^T, with v = a / (a0 + sign(a0) |a|) and v0 = 1
fn Mat make_householder(double[] a)
{
    double s = 0.0;
    foreach (x : a)
    {
        s += x * x;
    }
    double norm = math::sqrt(s);
    double d = a[0] + (a[0] >= 0 ? norm : -norm);
    double[MAXN] v;
    int n = (int)a.len;
    for (int i = 0; i < n; i++)
    {
        v[i] = a[i] / d;
    }
    v[0] = 1.0;
    double vv = 0.0;
    for (int i = 0; i < n; i++)
    {
        vv += v[i] * v[i];
    }
    Mat h = eye(n);
    for (int i = 0; i < n; i++)
    {
        for (int j = 0; j < n; j++)
        {
            h.set(i, j, h.at(i, j) - (2 / vv) * v[i] * v[j]);
        }
    }
    return h;
}

struct QrPair
{
    Mat q;
    Mat r;
}

fn QrPair qr(Mat a0)
{
    int m = a0.r;
    int n = a0.c;
    Mat a = a0;
    Mat q = eye(m);
    int iters = m == n ? n - 1 : n;
    for (int i = 0; i < iters; i++)
    {
        Mat h = eye(m);
        double[MAXN] col;
        for (int k = 0; k < m - i; k++)
        {
            col[k] = a.at(i + k, i);
        }
        Mat sub = make_householder(col[:m - i]);
        for (int r = 0; r < m - i; r++)
        {
            for (int c = 0; c < m - i; c++)
            {
                h.set(i + r, i + c, sub.at(r, c));
            }
        }
        q = matmul(&q, &h);
        a = matmul(&h, &a);
    }
    return { q, a };
}

fn void polyfit(double[] x, double[] y, int n, double[] sol)
{
    int m = (int)x.len;
    Mat a = zeros(m, n + 1);
    for (int i = 0; i < m; i++)
    {
        double p = 1.0;
        for (int j = 0; j <= n; j++)
        {
            a.set(i, j, p);
            p *= x[i];
        }
    }
    QrPair res = qr(a);
    int nn = res.r.c;
    double[MAXN] qtb;
    for (int i = 0; i < nn; i++)
    {
        double s = 0.0;
        for (int k = 0; k < res.q.r; k++)
        {
            s += res.q.at(k, i) * y[k];
        }
        qtb[i] = s;
    }
    for (int i = nn - 1; i >= 0; i--)
    {
        double s = 0.0;
        for (int j = i + 1; j < nn; j++)
        {
            s += res.r.at(i, j) * sol[j];
        }
        sol[i] = (qtb[i] - s) / res.r.at(i, i);
    }
}

// Python repr of round(x, 6); -0.0 shows as 0.0
fn String fmt(double x)
{
    String s = string::tformat("%.6f", x);
    while (s[s.len - 1] == '0' && s[s.len - 2] != '.')
    {
        s = s[:s.len - 1];
    }
    if (s.len == 4 && s[0] == '-' && s[1] == '0' && s[2] == '.' && s[3] == '0')
    {
        return "0.0";
    }
    return s;
}

fn void show_row(double[] row)
{
    io::print("[");
    foreach (j, v : row)
    {
        if (j > 0) io::print(" ");
        io::print(fmt(v));
    }
    io::printn("]");
}

fn void show(Mat* m)
{
    for (int i = 0; i < m.r; i++)
    {
        double[MAXN] row;
        for (int j = 0; j < m.c; j++)
        {
            row[j] = m.at(i, j);
        }
        show_row(row[:m.c]);
    }
}

fn void main()
{
    Mat a = zeros(3, 3);
    double[9] data = { 12, -51, 4, 6, 167, -68, -4, 24, -41 };
    for (int i = 0; i < 9; i++)
    {
        a.d[i] = data[i];
    }
    QrPair res = qr(a);
    io::printn("q:");
    show(&res.q);
    io::printn("r:");
    show(&res.r);

    double[11] x = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 };
    double[11] y = { 1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321 };
    double[3] sol;
    polyfit(&x, &y, 2, &sol);
    io::printn("\npolyfit:");
    show_row(&sol);
}
