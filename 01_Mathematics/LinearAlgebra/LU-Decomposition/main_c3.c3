// Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int N = 4; // the largest matrix; example 1 uses the top-left 3x3
alias Matrix = double[N][N];

fn Matrix matrix_multiply(int n, Matrix a, Matrix b)
{
    Matrix result;
    for (int i = 0; i < n; i++)
    {
        for (int j = 0; j < n; j++)
        {
            result[i][j] = 0.0;
            for (int k = 0; k < n; k++)
            {
                result[i][j] += a[i][k] * b[k][j];
            }
        }
    }
    return result;
}

fn Matrix pivotize(int n, Matrix m)
{
    Matrix im;
    for (int i = 0; i < n; i++)
    {
        for (int j = 0; j < n; j++) im[i][j] = i == j ? 1.0 : 0.0;
    }
    for (int i = 0; i < n; i++)
    {
        double max_val = m[i][i];
        int row = i;
        for (int j = i; j < n; j++)
        {
            if (m[j][i] > max_val)
            {
                max_val = m[j][i];
                row = j;
            }
        }
        if (i != row)
        {
            double[N] t = im[i];
            im[i] = im[row];
            im[row] = t;
        }
    }
    return im;
}

struct LuResult
{
    Matrix l;
    Matrix u;
    Matrix p;
}

fn LuResult lu(int n, Matrix a)
{
    LuResult r;
    for (int i = 0; i < n; i++)
    {
        for (int j = 0; j < n; j++)
        {
            r.l[i][j] = 0.0;
            r.u[i][j] = 0.0;
        }
    }
    r.p = pivotize(n, a);
    Matrix a2 = matrix_multiply(n, r.p, a);

    for (int j = 0; j < n; j++)
    {
        r.l[j][j] = 1.0;
        for (int i = 0; i < j + 1; i++)
        {
            double s1 = 0.0;
            for (int k = 0; k < i; k++) s1 += r.u[k][j] * r.l[i][k];
            r.u[i][j] = a2[i][j] - s1;
        }
        for (int i = j; i < n; i++)
        {
            double s2 = 0.0;
            for (int k = 0; k < j; k++) s2 += r.u[k][j] * r.l[i][k];
            r.l[i][j] = (a2[i][j] - s2) / r.u[j][j];
        }
    }
    return r;
}

// one value fixed to prec decimals (0 or 5), right-aligned to width
fn String fixed(double x, int width, int prec)
{
    String s = prec == 0 ? string::tformat("%.0f", x) : string::tformat("%.5f", x);
    int pad = width - (int)s.len;
    if (pad <= 0) return s;
    return string::tformat("%s%s", "        "[:pad], s);
}

// the title, then each row as "[ a  b  c ]"
fn void print_matrix(String title, int n, Matrix m, int width, int prec)
{
    io::printf("\n%s\n", title);
    for (int i = 0; i < n; i++)
    {
        io::print("[ ");
        for (int j = 0; j < n; j++)
        {
            if (j > 0) io::print("  ");
            io::print(fixed(m[i][j], width, prec));
        }
        io::printn(" ]");
    }
}

fn void main()
{
    Matrix a1;
    double[3][3] d1 = { { 1, 3, 5 }, { 2, 4, 7 }, { 1, 1, 0 } };
    for (int i = 0; i < 3; i++)
    {
        for (int j = 0; j < 3; j++) a1[i][j] = d1[i][j];
    }
    LuResult r1 = lu(3, a1);
    io::printn("EXAMPLE 1:-");
    print_matrix("A:", 3, a1, 1, 0);
    print_matrix("L:", 3, r1.l, 7, 5);
    print_matrix("U:", 3, r1.u, 8, 5);
    print_matrix("P:", 3, r1.p, 1, 0);

    Matrix a2 = { { 11, 9, 24, 2 }, { 1, 5, 2, 6 }, { 3, 17, 18, 1 }, { 2, 5, 7, 1 } };
    LuResult r2 = lu(4, a2);
    io::printn("\nEXAMPLE 2:-");
    print_matrix("A:", 4, a2, 2, 0);
    print_matrix("L:", 4, r2.l, 7, 5);
    print_matrix("U:", 4, r2.u, 8, 5);
    print_matrix("P:", 4, r2.p, 1, 0);
}
