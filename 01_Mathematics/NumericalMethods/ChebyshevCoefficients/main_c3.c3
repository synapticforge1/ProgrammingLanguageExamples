// Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The last column checks |approx - func(x)| < 1e-12: the digits of the difference itself (up to 4.7e-13) depend on the rounding of the math library (D74).
import std::io;
import std::math;

const int N = 10;

alias Func = fn double(double);

fn double test_func(double x)
{
    return math::cos(x);
}

fn double mapper(double x, double min_x, double max_x, double min_to, double max_to)
{
    return (x - min_x) / (max_x - min_x) * (max_to - min_to) + min_to;
}

fn double[N] cheb_coef(Func func, double min, double max)
{
    double[N] coef;
    for (int i = 0; i < N; i++)
    {
        // Nodes are calculated on the interval [-1, 1] then mapped to [min, max]
        double node = math::cos(math::PI * (i + 0.5) / N);
        double f = func(mapper(node, -1, 1, min, max)) * 2 / N;
        for (int j = 0; j < N; j++)
        {
            coef[j] += f * math::cos(math::PI * j * (i + 0.5) / N);
        }
    }
    return coef;
}

fn double cheb_approx(double x, int n, double min, double max, double[] coef)
{
    double x_mapped = mapper(x, min, max, -1, 1);
    if (n == 0) return 0;
    if (n == 1) return coef[0] / 2;

    double p0 = 1.0;       // T_0(x)
    double p1 = x_mapped;  // T_1(x)
    double res = coef[0] / 2 + coef[1] * p1;

    double two_x = 2 * x_mapped;
    for (int i = 2; i < n; i++)
    {
        double p2 = two_x * p1 - p0;
        res += coef[i] * p2;
        p0 = p1;
        p1 = p2;
    }
    return res;
}

fn void main()
{
    double min = 0;
    double max = 1;
    double[N] c = cheb_coef(&test_func, min, max);

    io::printn("Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12");
    for (int i = 0; i <= 20; i++)
    {
        double x = mapper(i, 0.0, 20.0, min, max);
        double f = test_func(x);
        double approx = cheb_approx(x, N, min, max, &c);
        io::printfn("\t%.3f \t%.10f \t%.10f \t%s", x, f, approx, math::abs(approx - f) < 1e-12 ? "yes" : "no");
    }
}
