// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

fn double[][] cholesky(double[][] a)
{
    int n = (int)a.len;
    double[][] ret = mem::new_array(double[], n);
    for (int i = 0; i < n; i++)
    {
        ret[i] = mem::new_array(double, n);
        for (int j = 0; j < n; j++) ret[i][j] = 0.0;
    }
    for (int r = 0; r < n; r++)
    {
        for (int c = 0; c <= r; c++)
        {
            double sum = 0.0;
            if (c == r)
            {
                for (int i = 0; i < c; i++) sum += ret[c][i] * ret[c][i];
                ret[c][c] = math::sqrt(a[c][c] - sum);
            }
            else
            {
                for (int i = 0; i < c; i++) sum += ret[r][i] * ret[c][i];
                ret[r][c] = (a[r][c] - sum) / ret[c][c];
            }
        }
    }
    return ret;
}

fn void print_matrix(double[][] a)
{
    foreach (row : a)
    {
        foreach (c, x : row)
        {
            if (c > 0) io::print(", ");
            io::printf("%9.5f", x);
        }
        io::printn("");
    }
}

fn void main()
{
    double[][] test1 = { { 25.0, 15.0, -5.0 }, { 15.0, 18.0, 0.0 }, { -5.0, 0.0, 11.0 } };
    double[][] test2 = { { 18.0, 22.0, 54.0, 42.0 }, { 22.0, 70.0, 86.0, 62.0 },
                         { 54.0, 86.0, 174.0, 134.0 }, { 42.0, 62.0, 134.0, 106.0 } };

    double[][] chol1 = cholesky(test1);
    double[][] chol2 = cholesky(test2);

    io::printn("Test 1: ");
    print_matrix(test1);
    io::printn("");
    io::printn("Lower Cholesky 1: ");
    print_matrix(chol1);
    io::printn("");
    io::printn("Test 2: ");
    print_matrix(test2);
    io::printn("");
    io::printn("Lower Cholesky 2: ");
    print_matrix(chol2);
}
