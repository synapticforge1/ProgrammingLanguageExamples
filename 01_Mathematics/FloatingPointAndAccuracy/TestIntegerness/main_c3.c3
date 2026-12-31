// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A complex number is a (real, imaginary) pair of doubles, as C3 has no complex type.
import std::io, std::math;

fn bool isint(double re, double im)
{
    return im == 0 && math::is_finite(re) && re == math::floor(re);
}

fn String py(bool b)
{
    return b ? "True" : "False";
}

fn void main()
{
    double[6] re = { 1.0, 2, 3.0, 4.1, 3, 5.6 };
    double[6] im = { 0, 0, 0.0, 0, 4, 0 };
    double zero = 0;
    double nan = zero / zero;
    double inf = 1.0 / zero;
    io::print("[");
    for (int i = 0; i < 6; i++)
    {
        if (i > 0) io::print(", ");
        io::print(py(isint(re[i], im[i])));
    }
    io::printn("]");

    io::printn(py(isint(25.000000, 0)));
    io::printn(py(isint(24.999999, 0)));
    io::printn(py(isint(25.000100, 0)));
    io::printn(py(isint(-2.1e120, 0)));
    io::printn(py(isint(-5e-2, 0)));
    io::printn(py(isint(nan, 0)));
    io::printn(py(isint(inf, 0)));
    io::printn(py(isint(5.0, 0.0)));
    io::printn(py(isint(5, -5)));
}
