// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The unused permutation sign d is left out.
import std::io;
import std::math;

const int N = 6;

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

// Lower Upper Decomposition (in place); false for a singular matrix
fn bool ludcmp(double[N][N]* a, int[N]* idx)
{
    double[N] vv; // Scaling information
    for (int i = 0; i < N; i++)
    {
        double max = 0;
        for (int j = 0; j < N; j++)
        {
            double temp = math::abs((*a)[i][j]);
            if (temp > max) max = temp;
        }
        if (max == 0) return false; // Singular Matrix!
        vv[i] = 1 / max; // Scaling
    }
    double tiny = 1e-20; // in case pivot element is zero
    for (int i = 0;; i++)
    {
        for (int j = 0; j < i; j++)
        {
            double sum = (*a)[j][i];
            for (int k = 0; k < j; k++) sum -= (*a)[j][k] * (*a)[k][i];
            (*a)[j][i] = sum;
        }
        int jmax = 0;
        double max = 0;
        for (int j = i; j < N; j++)
        {
            double sum = (*a)[j][i];
            for (int k = 0; k < i; k++) sum -= (*a)[j][k] * (*a)[k][i];
            (*a)[j][i] = sum;
            double temp = vv[j] * math::abs(sum);
            if (temp >= max)
            {
                max = temp;
                jmax = j;
            }
        }
        if (i <= jmax)
        {
            for (int j = 0; j < N; j++)
            {
                double temp = (*a)[jmax][j];
                (*a)[jmax][j] = (*a)[i][j];
                (*a)[i][j] = temp;
            }
            vv[jmax] = vv[i];
        }
        (*idx)[i] = jmax;
        if (i == N - 1) break;
        double t = (*a)[i][i];
        if (t == 0)
        {
            t = tiny;
            (*a)[i][i] = t;
        }
        t = 1 / t;
        for (int j = i + 1; j < N; j++) (*a)[j][i] *= t;
    }
    return true;
}

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
fn void lubksb(double[N][N]* a, int[N]* idx, double[N]* b)
{
    int ii = -1;
    for (int i = 0; i < N; i++)
    {
        int ix = (*idx)[i];
        double sum = (*b)[ix];
        (*b)[ix] = (*b)[i];
        if (ii > -1)
        {
            for (int j = ii; j < i; j++) sum -= (*a)[i][j] * (*b)[j];
        }
        else if (sum != 0)
        {
            ii = i;
        }
        (*b)[i] = sum;
    }
    for (int i = N - 1; i >= 0; i--)
    {
        double sum = (*b)[i];
        for (int j = i + 1; j < N; j++) sum -= (*a)[i][j] * (*b)[j];
        (*b)[i] = sum / (*a)[i][i];
    }
}

fn void main()
{
    double[N][N] a = {
        { 1.00, 0.00, 0.00, 0.00, 0.00, 0.00 },
        { 1.00, 0.63, 0.39, 0.25, 0.16, 0.10 },
        { 1.00, 1.26, 1.58, 1.98, 2.49, 3.13 },
        { 1.00, 1.88, 3.55, 6.70, 12.62, 23.80 },
        { 1.00, 2.51, 6.32, 15.88, 39.90, 100.28 },
        { 1.00, 3.14, 9.87, 31.01, 97.41, 306.02 }
    };
    double[N] b = { -0.01, 0.61, 0.91, 0.99, 0.60, 0.02 };
    int[N] idx;
    if (!ludcmp(&a, &idx)) return;
    lubksb(&a, &idx, &b);
    io::printfn("[%s, %s, %s, %s, %s, %s]", fmt(b[0]), fmt(b[1]), fmt(b[2]), fmt(b[3]), fmt(b[4]), fmt(b[5]));
}
