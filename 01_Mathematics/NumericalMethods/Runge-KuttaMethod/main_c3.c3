// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Prints the lines of main_py.py; the "relative error" is the absolute one: y minus the exact solution.
import std::io;
import std::math;

const int N = 100;

alias Deriv = fn double(double, double);

fn void rk4(Deriv f, double x0, double y0, double x1, int n, double[] vx, double[] vy)
{
    double h = (x1 - x0) / n;
    double x = x0;
    double y = y0;
    vx[0] = x;
    vy[0] = y;

    for (int i = 1; i <= n; i++)
    {
        double k1 = h * f(x, y);
        double k2 = h * f(x + 0.5 * h, y + 0.5 * k1);
        double k3 = h * f(x + 0.5 * h, y + 0.5 * k2);
        double k4 = h * f(x + h, y + k3);
        x = x0 + i * h;
        y = y + (k1 + k2 + k2 + k3 + k3 + k4) / 6;
        vx[i] = x;
        vy[i] = y;
    }
}

fn double f(double x, double y)
{
    return x * math::sqrt(y);
}

fn void main()
{
    double[N + 1] vx;
    double[N + 1] vy;
    rk4(&f, 0, 1, 10, N, &vx, &vy);

    for (int i = 0; i <= N; i += 10)
    {
        double x = vx[i];
        double y = vy[i];
        double q = 4 + x * x;
        double relative_error = y - q * q / 16;
        io::printfn("y(%4.1f) =%10.5f (relative error:%+12.4e)", x, y, relative_error);
    }
}
