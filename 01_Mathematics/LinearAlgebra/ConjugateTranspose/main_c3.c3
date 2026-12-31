// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

struct Cx
{
    double re;
    double im;
}

struct Matrix
{
    int rows;
    int cols;
    Cx[9] e;
}

fn Cx conjugate(Cx c)
{
    return { c.re, -c.im };
}

fn Cx plus(Cx a, Cx b)
{
    return { a.re + b.re, a.im + b.im };
}

fn Cx times(Cx a, Cx b)
{
    return { a.re * b.re - a.im * b.im, a.re * b.im + a.im * b.re };
}

fn Cx Matrix.at(&self, int i, int j)
{
    return self.e[i * self.cols + j];
}

fn void Matrix.set(&self, int i, int j, Cx v)
{
    self.e[i * self.cols + j] = v;
}

fn Matrix conjugate_transpose(Matrix m)
{
    Matrix r = { .rows = m.cols, .cols = m.rows };
    for (int i = 0; i < m.cols; i++)
    {
        for (int j = 0; j < m.rows; j++) r.set(i, j, conjugate(m.at(j, i)));
    }
    return r;
}

fn Matrix mmul(Matrix a, Matrix b)
{
    Matrix r = { .rows = a.rows, .cols = b.cols };
    for (int i = 0; i < a.rows; i++)
    {
        for (int j = 0; j < b.cols; j++)
        {
            Cx sum = { 0.0, 0.0 };
            for (int k = 0; k < a.cols; k++) sum = plus(sum, times(a.at(i, k), b.at(k, j)));
            r.set(i, j, sum);
        }
    }
    return r;
}

fn Matrix mi(int n)
{
    Matrix r = { .rows = n, .cols = n };
    for (int i = 0; i < n; i++) r.set(i, i, { 1.0, 0.0 });
    return r;
}

fn bool is_equal(Matrix a, Matrix b)
{
    if (a.rows != b.rows || a.cols != b.cols) return false;
    for (int i = 0; i < a.rows; i++)
    {
        for (int j = 0; j < a.cols; j++)
        {
            Cx x = a.at(i, j);
            Cx y = b.at(i, j);
            if (!(math::abs(x.re - y.re) < 1e-14 && math::abs(x.im - y.im) < 1e-14)) return false;
        }
    }
    return true;
}

fn bool is_hermitian(Matrix m, Matrix ct)
{
    return is_equal(m, ct);
}

fn bool is_normal(Matrix m, Matrix ct)
{
    return is_equal(mmul(m, ct), mmul(ct, m));
}

fn bool is_unitary(Matrix m, Matrix ct)
{
    Matrix mct = mmul(m, ct);
    Matrix ctm = mmul(ct, m);
    return is_equal(mct, ctm) && is_equal(mct, mi(mct.rows));
}

fn String yn(bool b)
{
    return b ? "True" : "False";
}

fn void printm(String comment, Matrix m)
{
    io::printn(comment);
    String[9] fields;
    usz width = 0;
    for (int i = 0; i < m.rows; i++)
    {
        for (int j = 0; j < m.cols; j++)
        {
            Cx c = m.at(i, j);
            String f = string::tformat("%g%+gj", c.re, c.im);
            fields[i * m.cols + j] = f;
            if (f.len > width) width = f.len;
        }
    }
    for (int i = 0; i < m.rows; i++)
    {
        for (int j = 0; j < m.cols; j++)
        {
            String f = fields[i * m.cols + j];
            if (j > 0) io::print(", ");
            for (usz p = f.len; p < width; p++) io::print(" ");
            io::print(f);
        }
        io::printn("");
    }
}

fn void main()
{
    double x = math::sqrt(2.0) / 2.0;

    Matrix m1 = { .rows = 2, .cols = 2 };
    m1.set(0, 0, { 3.0, 0.0 });
    m1.set(0, 1, { 2.0, 1.0 });
    m1.set(1, 0, { 2.0, -1.0 });
    m1.set(1, 1, { 1.0, 0.0 });

    Matrix m2 = { .rows = 3, .cols = 3 };
    double[9] d2 = { 1, 1, 0, 0, 1, 1, 1, 0, 1 };
    for (int i = 0; i < 9; i++) m2.e[i] = { d2[i], 0.0 };

    Matrix m3 = { .rows = 3, .cols = 3 };
    m3.set(0, 0, { x, 0.0 });
    m3.set(0, 1, { x, 0.0 });
    m3.set(1, 0, { 0.0, -x });
    m3.set(1, 1, { 0.0, x });
    m3.set(2, 2, { 0.0, 1.0 });

    Matrix[3] matrices = { m1, m2, m3 };
    foreach (matrix : matrices)
    {
        io::printn("");
        printm("Matrix:", matrix);
        Matrix ct = conjugate_transpose(matrix);
        printm("Its conjugate transpose:", ct);
        io::printfn("Hermitian? %s.", yn(is_hermitian(matrix, ct)));
        io::printfn("Normal?    %s.", yn(is_normal(matrix, ct)));
        io::printfn("Unitary?   %s.", yn(is_unitary(matrix, ct)));
    }
}
