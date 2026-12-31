// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Transliterated from main_v.v (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

const int DEGREE = 2;
const int M = DEGREE + 1; // the number of coefficients
const int LEN = 11;       // the number of points

// solve returns x with a * x = b (a square, non-singular), using
// Gaussian elimination with partial pivoting.
fn double[M] solve(double[M][M] m, double[M] x)
{
    for (int col = 0; col < M; col++)
    {
        int piv = col;
        for (int r = col + 1; r < M; r++)
        {
            if (math::abs(m[r][col]) > math::abs(m[piv][col])) piv = r;
        }
        if (piv != col)
        {
            double[M] row = m[col];
            m[col] = m[piv];
            m[piv] = row;
            double t = x[col];
            x[col] = x[piv];
            x[piv] = t;
        }
        for (int r = col + 1; r < M; r++)
        {
            double factor = m[r][col] / m[col][col];
            for (int c = col; c < M; c++) m[r][c] -= factor * m[col][c];
            x[r] -= factor * x[col];
        }
    }
    double[M] out;
    for (int i = M - 1; i >= 0; i--)
    {
        double s = x[i];
        for (int c = i + 1; c < M; c++) s -= m[i][c] * out[c];
        out[i] = s / m[i][i];
    }
    return out;
}

// polyfit returns the coefficients (highest degree first) of the
// degree-DEGREE polynomial minimising the squared error on (xs, ys).
fn double[M] polyfit(double[LEN] xs, double[LEN] ys)
{
    // Powers of x, computed once: xp[k][i] = xs[i]^k.
    double[LEN][2 * DEGREE + 1] xp;
    for (int i = 0; i < LEN; i++) xp[0][i] = 1.0;
    for (int k = 1; k <= 2 * DEGREE; k++)
    {
        for (int i = 0; i < LEN; i++) xp[k][i] = xp[k - 1][i] * xs[i];
    }
    // Normal equations: a[p][q] = sum_i x_i^(p+q), b[p] = sum_i y_i x_i^p.
    double[M][M] a;
    double[M] b;
    for (int p = 0; p < M; p++)
    {
        for (int q = 0; q < M; q++)
        {
            for (int i = 0; i < LEN; i++) a[p][q] += xp[p + q][i];
        }
        for (int i = 0; i < LEN; i++) b[p] += ys[i] * xp[p][i];
    }
    double[M] asc = solve(a, b); // ascending powers: b[0] + b[1] x + ...
    double[M] desc;
    for (int i = 0; i < M; i++) desc[i] = asc[M - 1 - i];
    return desc;
}

fn void main()
{
    double[LEN] xs = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 };
    double[LEN] ys = { 1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321 };
    double[M] c = polyfit(xs, ys);
    io::printfn("Coefficients (High to Low): [%.1f, %.1f, %.1f]", c[0], c[1], c[2]);
    io::printfn("Equation: %.1fx^2 + %.1fx + %.1f", c[0], c[1], c[2]);
}
