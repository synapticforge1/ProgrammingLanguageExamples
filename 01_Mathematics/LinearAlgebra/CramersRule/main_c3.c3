// Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int N = 4;
const int NPERM = 24; // N!

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number
fn String fmt(double x)
{
    String s = string::tformat("%.14g", x);
    foreach (c : s)
    {
        if (c == '.' || c == 'e') return s;
    }
    return string::tformat("%s.0", s);
}

// johnson_trotter: the state lives in a struct (C3 has no nested functions); perms holds NPERM rows of N entries
struct Perms
{
    int[N] p;
    int[N] q;
    int[N] d;
    int sign;
    int count;
    int[N * NPERM] perms;
    int[NPERM] signs;
}

fn void Perms.permute(Perms* self, int k)
{
    if (k >= N)
    {
        for (int j = 0; j < N; j++) self.perms[self.count * N + j] = self.p[j];
        self.signs[self.count] = self.sign;
        self.count++;
        self.sign *= -1;
        return;
    }
    self.permute(k + 1);
    for (int i = 0; i < k; i++)
    {
        int idx = self.q[k] + self.d[k];
        int z = self.p[idx];
        self.p[self.q[k]] = z;
        self.p[idx] = k;
        self.q[z] = self.q[k];
        self.q[k] = idx;
        self.permute(k + 1);
    }
    self.d[k] *= -1;
}

fn double determinant(double[N][N] m)
{
    Perms jt;
    for (int i = 0; i < N; i++)
    {
        jt.p[i] = i;
        jt.q[i] = i;
        jt.d[i] = -1;
    }
    jt.sign = 1;
    jt.count = 0;
    jt.permute(0);
    double sum = 0.0;
    for (int i = 0; i < jt.count; i++)
    {
        double prod = 1.0;
        for (int j = 0; j < N; j++) prod *= m[j][jt.perms[i * N + j]];
        sum += (double)jt.signs[i] * prod;
    }
    return sum;
}

fn double[N] cramer(double[N][N] m, double[N] d)
{
    double divisor = determinant(m);
    double[N] v;
    for (int i = 0; i < N; i++)
    {
        double[N][N] num = m;
        for (int j = 0; j < N; j++) num[j][i] = d[j];
        v[i] = determinant(num) / divisor;
    }
    return v;
}

fn void main()
{
    double[N][N] m = {
        { 2.0, -1.0, 5.0, 1.0 },
        { 3.0, 2.0, 2.0, -6.0 },
        { 1.0, 3.0, 3.0, -1.0 },
        { 5.0, -2.0, -3.0, 3.0 }
    };
    double[N] d = { -3.0, -32.0, -47.0, 49.0 };
    double[N] r = cramer(m, d);
    io::printfn("w = %s, x = %s, y = %s, z = %s", fmt(r[0]), fmt(r[1]), fmt(r[2]), fmt(r[3]));
}
