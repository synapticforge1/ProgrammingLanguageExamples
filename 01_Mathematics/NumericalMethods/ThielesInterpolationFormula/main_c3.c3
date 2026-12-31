// Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The 10 printed decimals are the stable ones: reciprocal differences magnify rounding, so later ones depend on the math library (D74).
// C3 has no closures, so the inverse is a struct that keeps the table and the top row of rho.
import std::io;
import std::math;

const int N = 32;

struct Thiele
{
    double[N] x;
    double[N] y;
    double[N] rho0;
}

fn Thiele thiele_interpolator(double[N] x, double[N] y)
{
    double[N][N] rho;
    for (int i = 0; i < N; i++) rho[i][0] = y[i];
    for (int i = 0; i < N - 1; i++)
    {
        rho[i][1] = (x[i] - x[i + 1]) / (rho[i][0] - rho[i + 1][0]);
    }
    for (int i = 2; i < N; i++)
    {
        for (int j = 0; j < N - i; j++)
        {
            rho[j][i] = (x[j] - x[j + i]) / (rho[j][i - 1] - rho[j + 1][i - 1]) + rho[j + 1][i - 2];
        }
    }
    return { x, y, rho[0] };
}

fn double Thiele.interpolate(&self, double xin)
{
    double a = 0.0;
    for (int i = N - 1; i > 1; i--)
    {
        a = (xin - self.x[i - 1]) / (self.rho0[i] - self.rho0[i - 2] + a);
    }
    return self.y[0] + (xin - self.x[0]) / (self.rho0[1] + a);
}

fn void main()
{
    // task 1: build 32 row trig table
    double[N] x_val;
    double[N] t_sin;
    double[N] t_cos;
    double[N] t_tan;
    for (int i = 0; i < N; i++)
    {
        x_val[i] = i * 0.05;
        t_sin[i] = math::sin(x_val[i]);
        t_cos[i] = math::cos(x_val[i]);
        t_tan[i] = math::tan(x_val[i]);
    }

    // task 2: define inverses
    Thiele i_sin = thiele_interpolator(t_sin, x_val);
    Thiele i_cos = thiele_interpolator(t_cos, x_val);
    Thiele i_tan = thiele_interpolator(t_tan, x_val);

    // task 3: demonstrate identities
    io::printfn("%.10f", 6 * i_sin.interpolate(0.5));
    io::printfn("%.10f", 3 * i_cos.interpolate(0.5));
    io::printfn("%.10f", 4 * i_tan.interpolate(1.0));
}
