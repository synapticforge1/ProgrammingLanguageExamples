// Rosetta Code: Strassen's algorithm - https://rosettacode.org/wiki/Strassen's_algorithm
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The matrices print like main_py.py (whole numbers after rounding).
import std::io;
import std::math;

struct Matrix
{
    int rows;
    int cols;
    double[] v;
}

fn Matrix mat_new(int rows, int cols)
{
    Matrix m;
    m.rows = rows;
    m.cols = cols;
    m.v = mem::new_array(double, (usz)(rows * cols));
    for (int i = 0; i < rows * cols; i++) m.v[i] = 0.0;
    return m;
}

fn void mat_free(Matrix m)
{
    free(m.v);
}

fn Matrix mat_from(int n, double[] vals)
{
    Matrix m = mat_new(n, n);
    for (int i = 0; i < n * n; i++) m.v[i] = vals[i];
    return m;
}

fn Matrix add(Matrix a, Matrix b)
{
    Matrix c = mat_new(a.rows, a.cols);
    for (int i = 0; i < a.rows * a.cols; i++) c.v[i] = a.v[i] + b.v[i];
    return c;
}

fn Matrix sub(Matrix a, Matrix b)
{
    Matrix c = mat_new(a.rows, a.cols);
    for (int i = 0; i < a.rows * a.cols; i++) c.v[i] = a.v[i] - b.v[i];
    return c;
}

fn Matrix mul(Matrix a, Matrix b)
{
    Matrix c = mat_new(a.rows, b.cols);
    for (int i = 0; i < a.rows; i++)
    {
        for (int j = 0; j < b.cols; j++)
        {
            for (int k = 0; k < b.rows; k++)
            {
                c.v[i * c.cols + j] += a.v[i * a.cols + k] * b.v[k * b.cols + j];
            }
        }
    }
    return c;
}

// Quarter q (0..3: top-left, top-right, bottom-left, bottom-right) of a square matrix.
fn Matrix quarter(Matrix m, int q)
{
    int h = m.rows / 2;
    int r0 = (q / 2) * h;
    int c0 = (q % 2) * h;
    Matrix out = mat_new(h, h);
    for (int i = 0; i < h; i++)
    {
        for (int j = 0; j < h; j++) out.v[i * h + j] = m.v[(r0 + i) * m.cols + c0 + j];
    }
    return out;
}

fn Matrix from_quarters(Matrix[4] q)
{
    int h = q[0].rows;
    Matrix m = mat_new(2 * h, 2 * h);
    for (int k = 0; k < 4; k++)
    {
        int r0 = (k / 2) * h;
        int c0 = (k % 2) * h;
        for (int i = 0; i < h; i++)
        {
            for (int j = 0; j < h; j++) m.v[(r0 + i) * m.cols + c0 + j] = q[k].v[i * h + j];
        }
    }
    return m;
}

fn Matrix strassen(Matrix a, Matrix b)
{
    assert(a.rows == a.cols && b.rows == b.cols && a.rows == b.rows, "Matrices must be square and of equal size.");
    assert(a.rows != 0 && (a.rows & (a.rows - 1)) == 0, "Size of matrices must be a power of two.");
    if (a.rows == 1) return mul(a, b);

    Matrix[4] qa;
    Matrix[4] qb;
    for (int k = 0; k < 4; k++)
    {
        qa[k] = quarter(a, k);
        qb[k] = quarter(b, k);
    }
    Matrix[10] t;
    t[0] = sub(qa[1], qa[3]);
    t[1] = add(qb[2], qb[3]);
    t[2] = add(qa[0], qa[3]);
    t[3] = add(qb[0], qb[3]);
    t[4] = sub(qa[0], qa[2]);
    t[5] = add(qb[0], qb[1]);
    t[6] = add(qa[0], qa[1]);
    t[7] = sub(qb[1], qb[3]);
    t[8] = sub(qb[2], qb[0]);
    t[9] = add(qa[2], qa[3]);
    Matrix p1 = strassen(t[0], t[1]);
    Matrix p2 = strassen(t[2], t[3]);
    Matrix p3 = strassen(t[4], t[5]);
    Matrix p4 = strassen(t[6], qb[3]);
    Matrix p5 = strassen(qa[0], t[7]);
    Matrix p6 = strassen(qa[3], t[8]);
    Matrix p7 = strassen(t[9], qb[0]);

    Matrix[4] q;
    Matrix x = add(p1, p2);
    Matrix y = sub(x, p4);
    q[0] = add(y, p6);
    q[1] = add(p4, p5);
    q[2] = add(p6, p7);
    Matrix u = sub(p2, p3);
    Matrix v = add(u, p5);
    q[3] = sub(v, p7);
    Matrix result = from_quarters(q);

    for (int k = 0; k < 4; k++)
    {
        mat_free(qa[k]);
        mat_free(qb[k]);
        mat_free(q[k]);
    }
    for (int k = 0; k < 10; k++) mat_free(t[k]);
    mat_free(p1);
    mat_free(p2);
    mat_free(p3);
    mat_free(p4);
    mat_free(p5);
    mat_free(p6);
    mat_free(p7);
    mat_free(x);
    mat_free(y);
    mat_free(u);
    mat_free(v);
    return result;
}

// Prints like Python: [[19, 22], [43, 50]]; every value is rounded to a whole number.
fn void print_matrix(String label, Matrix m)
{
    io::print(label);
    io::print("[");
    for (int i = 0; i < m.rows; i++)
    {
        if (i > 0) io::print(", ");
        io::print("[");
        for (int j = 0; j < m.cols; j++)
        {
            if (j > 0) io::print(", ");
            long r = (long)math::round(m.v[i * m.cols + j]);
            io::printf("%d", r);
        }
        io::print("]");
    }
    io::printn("]");
}

fn void main()
{
    Matrix a = mat_from(2, { 1, 2, 3, 4 });
    Matrix b = mat_from(2, { 5, 6, 7, 8 });
    Matrix c = mat_from(4, { 1, 1, 1, 1, 2, 4, 8, 16, 3, 9, 27, 81, 4, 16, 64, 256 });
    Matrix d = mat_from(4, {
        4, -3, 4.0 / 3, -1.0 / 4,
        -13.0 / 3, 19.0 / 4, -7.0 / 3, 11.0 / 24,
        3.0 / 2, -2, 7.0 / 6, -1.0 / 4,
        -1.0 / 6, 1.0 / 4, -1.0 / 6, 1.0 / 24 });
    Matrix e = mat_from(4, { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16 });
    Matrix f = mat_from(4, { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1 });

    io::printn("Naive matrix multiplication:");
    Matrix r = mul(a, b);
    print_matrix("  a * b = ", r);
    mat_free(r);
    r = mul(c, d);
    print_matrix("  c * d = ", r);
    mat_free(r);
    r = mul(e, f);
    print_matrix("  e * f = ", r);
    mat_free(r);

    io::printn("Strassen's matrix multiplication:");
    r = strassen(a, b);
    print_matrix("  a * b = ", r);
    mat_free(r);
    r = strassen(c, d);
    print_matrix("  c * d = ", r);
    mat_free(r);
    r = strassen(e, f);
    print_matrix("  e * f = ", r);
    mat_free(r);

    mat_free(a);
    mat_free(b);
    mat_free(c);
    mat_free(d);
    mat_free(e);
    mat_free(f);
}
