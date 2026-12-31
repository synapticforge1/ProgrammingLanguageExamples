// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// drops the zero coefficients at the end of the slice and returns the degree
fn int degree(double[]* poly)
{
    while (poly.len > 0 && (*poly)[poly.len - 1] == 0) *poly = (*poly)[:poly.len - 1]; // normalize
    return (int)poly.len - 1;
}

struct Result
{
    double[] q;
    double[] r;
}

fn Result poly_div(double[] n, double[] d_in)
{
    double[] big_n = mem::talloc_array(double, n.len);
    foreach (i, x : n) big_n[i] = x;
    double[] big_d = d_in;
    int dd = degree(&big_d);
    int dn = degree(&big_n);
    assert(dd >= 0, "division by zero");
    if (dn < dd)
    {
        double[] zero = mem::talloc_array(double, 1);
        zero[0] = 0;
        return { zero, big_n };
    }
    double[] q = mem::talloc_array(double, dn);
    foreach (&x : q) *x = 0;
    while (dn >= dd)
    {
        int shift = dn - dd;
        double[] d = mem::talloc_array(double, shift + big_d.len);
        foreach (i, &x : d) *x = (int)i < shift ? 0.0 : big_d[(int)i - shift];
        double mult = big_n[^1] / d[^1];
        q[shift] = mult;
        foreach (&coeff : d) *coeff *= mult;
        foreach (i, coeff : d) big_n[i] -= coeff;
        dn = degree(&big_n);
    }
    return { q, big_n };
}

// prints the coefficients as a list; suffix follows a whole number ("" for the input, ".0" for the results)
fn void show(double[] poly, String suffix)
{
    io::print("[");
    foreach (i, x : poly)
    {
        if (i > 0) io::print(", ");
        io::printf("%.14g%s", x, x == (double)(long)x ? suffix : "");
    }
    io::print("]");
}

fn void main() => @pool()
{
    double[4] n = { -42, 0, -12, 1 };
    double[4] d = { -3, 1, 0, 0 };
    io::printn("POLYNOMIAL LONG DIVISION");
    io::print("  ");
    show(&n, "");
    io::print(" / ");
    show(&d, "");
    io::printn(" =");
    Result res = poly_div(&n, &d);
    io::print(" ");
    show(res.q, ".0");
    io::print(" remainder ");
    show(res.r, ".0");
    io::printn();
}
