// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

const int MAXN = 9;
alias Func = fn double(double);

// The rule with n nodes: Legendre polynomial coefficients (lcoef[n][i] belongs to x^i), roots and weights
struct Legendre
{
    int n;
    double[MAXN + 1][MAXN + 1] lcoef;
    double[MAXN] lroots;
    double[MAXN] weight;
}

fn void Legendre.coef(&self)
{
    self.lcoef[0][0] = 1;
    self.lcoef[1][1] = 1;
    for (int n = 2; n <= self.n; n++)
    {
        double d = n;
        self.lcoef[n][0] = -(d - 1) * self.lcoef[n - 2][0] / d;
        for (int i = 1; i <= n; i++)
        {
            self.lcoef[n][i] = ((2 * d - 1) * self.lcoef[n - 1][i - 1] - (d - 1) * self.lcoef[n - 2][i]) / d;
        }
    }
}

fn double Legendre.eval(&self, int n, double x)
{
    double s = self.lcoef[n][n];
    for (int i = n; i > 0; i--) s = s * x + self.lcoef[n][i - 1];
    return s;
}

fn double Legendre.diff(&self, double x)
{
    return self.n * (x * self.eval(self.n, x) - self.eval(self.n - 1, x)) / (x * x - 1);
}

fn void Legendre.roots(&self)
{
    for (int i = 1; i <= self.n; i++)
    {
        double x = math::cos(math::PI * (i - 0.25) / (self.n + 0.5));
        double x1;
        // Note (64-bit floats): waiting for x == x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the loop.
        do
        {
            x1 = x;
            x -= self.eval(self.n, x) / self.diff(x);
        } while (math::abs(x - x1) > 1e-14);
        self.lroots[i - 1] = x;

        x1 = self.diff(x);
        self.weight[i - 1] = 2 / ((1 - x * x) * x1 * x1);
    }
}

fn double Legendre.integrate(&self, Func f, double a, double b)
{
    double c1 = (b - a) / 2;
    double c2 = (b + a) / 2;
    double sum = 0;
    for (int i = 0; i < self.n; i++) sum += self.weight[i] * f(c1 * self.lroots[i] + c2);
    return c1 * sum;
}

fn double exp(double x) => math::exp(x);

fn void main()
{
    for (int n = 3; n <= MAXN; n++)
    {
        Legendre rule = { .n = n };
        rule.coef();
        rule.roots();
        io::printfn("%d   %.10g", n, rule.integrate(&exp, -3, 3));
    }
}
