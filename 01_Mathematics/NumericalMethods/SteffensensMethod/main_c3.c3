// Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module steffensen;
import std::io, std::math;

alias Fun = fn double(double);

fn double aitken(Fun func, double p0)
{
    double p1 = func(p0);
    double p2 = func(p1);
    double p1m0 = p1 - p0;
    return p0 - p1m0 * p1m0 / (p2 - 2.0 * p1 + p0);
}

fn double steffensen_aitken(Fun func, double pinit, double tol, int maxiter)
{
    double p0 = pinit;
    double p = aitken(func, p0);
    int iter = 1;
    while (math::abs(p - p0) > tol && iter < maxiter)
    {
        p0 = p;
        p = aitken(func, p0);
        ++iter;
    }
    if (math::abs(p - p0) > tol) return double::nan;
    return p;
}

fn double de_casteljau(double c0, double c1, double c2, double t)
{
    double s = 1.0 - t;
    double c01 = s * c0 + t * c1;
    double c12 = s * c1 + t * c2;
    return s * c01 + t * c12;
}

fn double x_convex_left_parabola(double t) => de_casteljau(2.0, -8.0, 2.0, t);

fn double y_convex_right_parabola(double t) => de_casteljau(1.0, 2.0, 3.0, t);

fn double implicit_equation(double x, double y) => 5.0 * x * x + y - 5.0;

fn double f(double t)
{
    double x = x_convex_left_parabola(t);
    double y = y_convex_right_parabola(t);
    return implicit_equation(x, y) + t;
}

fn void main()
{
    double t0 = 0.0;
    for (int i = 0; i < 11; ++i)
    {
        io::printf("t0 = %.1f : ", t0);
        double t = steffensen_aitken(&f, t0, 0.00000001, 1000);
        if (math::is_nan(t))
        {
            io::printn("no answer");
        }
        else
        {
            double x = x_convex_left_parabola(t);
            double y = y_convex_right_parabola(t);
            if (math::abs(implicit_equation(x, y)) <= 0.000001)
            {
                io::printfn("intersection at (%.10f, %.10f)", x, y);
            }
            else
            {
                io::printn("spurious solution");
            }
        }
        t0 += 0.1;
    }
}
