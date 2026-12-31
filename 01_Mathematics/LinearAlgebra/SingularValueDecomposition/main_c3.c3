// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One-sided Jacobi method, needs m >= n (matrices are flat arrays with row stride 4). Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits (D74).
import std::io;
import std::math;

const int STRIDE = 4;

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

fn void print_row(double[] r, int off, int n)
{
    io::print("[");
    for (int j = 0; j < n; j++)
    {
        if (j > 0) io::print(", ");
        io::print(fmt(r[off + j]));
    }
    io::printn("]");
}

// a = u * diag(sigma) * vt
fn void svd(int m, int n, double[] a, double[] u, double[] sigma, double[] vt)
{
    double[16] w;
    double[16] v;
    double[16] uu;
    double[4] sg;
    int[4] order;
    for (int i = 0; i < m; i++)
    {
        for (int j = 0; j < n; j++) w[i * STRIDE + j] = a[i * STRIDE + j];
    }
    for (int i = 0; i < n; i++)
    {
        for (int j = 0; j < n; j++) v[i * STRIDE + j] = i == j ? 1.0 : 0.0;
    }
    for (int sweep = 0; sweep < 100; sweep++)
    {
        double off = 0.0;
        for (int p = 0; p < n - 1; p++)
        {
            for (int q = p + 1; q < n; q++)
            {
                double alpha = 0.0;
                double beta = 0.0;
                double gamma = 0.0;
                for (int i = 0; i < m; i++)
                {
                    alpha += w[i * STRIDE + p] * w[i * STRIDE + p];
                    beta += w[i * STRIDE + q] * w[i * STRIDE + q];
                    gamma += w[i * STRIDE + p] * w[i * STRIDE + q];
                }
                off = math::max(off, math::abs(gamma));
                if (alpha == 0.0 || beta == 0.0 || math::abs(gamma) <= 1e-14 * math::sqrt(alpha * beta)) continue;
                double zeta = (beta - alpha) / (2.0 * gamma);
                double tt = 1.0 / (math::abs(zeta) + math::sqrt(1.0 + zeta * zeta));
                double t = zeta < 0.0 ? -tt : tt;
                double c = 1.0 / math::sqrt(1.0 + t * t);
                double s = c * t;
                for (int i = 0; i < m; i++)
                {
                    double wp = w[i * STRIDE + p];
                    double wq = w[i * STRIDE + q];
                    w[i * STRIDE + p] = c * wp - s * wq;
                    w[i * STRIDE + q] = s * wp + c * wq;
                }
                for (int i = 0; i < n; i++)
                {
                    double vp = v[i * STRIDE + p];
                    double vq = v[i * STRIDE + q];
                    v[i * STRIDE + p] = c * vp - s * vq;
                    v[i * STRIDE + q] = s * vp + c * vq;
                }
            }
        }
        if (off < 1e-13) break;
    }
    for (int j = 0; j < n; j++)
    {
        double norm = 0.0;
        for (int i = 0; i < m; i++) norm += w[i * STRIDE + j] * w[i * STRIDE + j];
        sg[j] = math::sqrt(norm);
        for (int i = 0; i < m; i++) uu[i * STRIDE + j] = sg[j] > 0.0 ? w[i * STRIDE + j] / sg[j] : 0.0;
    }
    // order of the columns by singular value, descending (insertion sort, stable)
    for (int j = 0; j < n; j++)
    {
        int k = j;
        while (k > 0 && sg[order[k - 1]] < sg[j])
        {
            order[k] = order[k - 1];
            k--;
        }
        order[k] = j;
    }
    for (int nj = 0; nj < n; nj++)
    {
        int oj = order[nj];
        sigma[nj] = sg[oj];
        for (int i = 0; i < m; i++) u[i * STRIDE + nj] = uu[i * STRIDE + oj];
        for (int i = 0; i < n; i++) vt[nj * STRIDE + i] = v[i * STRIDE + oj];
    }
    for (int j = 0; j < n; j++)
    {
        double first = 0.0;
        for (int i = 0; i < m; i++)
        {
            if (math::abs(u[i * STRIDE + j]) > 1e-9)
            {
                first = u[i * STRIDE + j];
                break;
            }
        }
        if (first < 0.0)
        {
            for (int i = 0; i < m; i++) u[i * STRIDE + j] = -u[i * STRIDE + j];
            for (int i = 0; i < n; i++) vt[j * STRIDE + i] = -vt[j * STRIDE + i];
        }
    }
}

fn void main()
{
    int[2] dim_m = { 2, 3 };
    double[16] d0 = { 3, 0, 0, 0, 4, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
    double[16] d1 = { 1, 2, 0, 0, 4, 5, 0, 0, 5, 3, 0, 0, 0, 0, 0, 0 };
    for (int idx = 0; idx < 2; idx++)
    {
        int m = dim_m[idx];
        int n = 2;
        double[16] a = idx == 0 ? d0 : d1;
        double[16] u;
        double[16] vt;
        double[4] sigma;
        svd(m, n, &a, &u, &sigma, &vt);
        if (idx > 0) io::printn("");
        io::printfn("A (%d x %d):", m, n);
        for (int i = 0; i < m; i++) print_row(&a, i * STRIDE, n);
        io::printn("\nU Factor:");
        for (int i = 0; i < m; i++) print_row(&u, i * STRIDE, n);
        io::printn("\nSingular Values:");
        print_row(&sigma, 0, n);
        io::printn("\nVT Factor:");
        for (int i = 0; i < n; i++) print_row(&vt, i * STRIDE, n);
        double err = 0.0;
        for (int i = 0; i < m; i++)
        {
            for (int j = 0; j < n; j++)
            {
                double sum = 0.0;
                for (int k = 0; k < n; k++) sum += u[i * STRIDE + k] * sigma[k] * vt[k * STRIDE + j];
                err = math::max(err, math::abs(sum - a[i * STRIDE + j]));
            }
        }
        io::printfn("\nU * Sigma * VT reproduces A: %s", err < 1e-12 ? "yes" : "no");
    }
}
