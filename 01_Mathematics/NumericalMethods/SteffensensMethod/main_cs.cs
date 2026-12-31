// Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
// Transliterated from main_java.java (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Globalization;

CultureInfo.CurrentCulture = CultureInfo.InvariantCulture; // a decimal point on every system

double t0 = 0.0;
for (int i = 0; i < 11; ++i)
{
    Console.Write($"t0 = {t0:F1} : ");
    double? answer = SteffensenAitken(F, t0, 0.00000001, 1000);
    if (answer is double t)
    {
        double x = XConvexLeftParabola(t);
        double y = YConvexRightParabola(t);
        if (Math.Abs(ImplicitEquation(x, y)) <= 0.000001)
            Console.WriteLine($"intersection at ({x:F10}, {y:F10})");
        else
            Console.WriteLine("spurious solution");
    }
    else
    {
        Console.WriteLine("no answer");
    }
    t0 += 0.1;
}

static double Aitken(Func<double, double> f, double p0)
{
    double p1 = f(p0);
    double p2 = f(p1);
    double p1m0 = p1 - p0;
    return p0 - p1m0 * p1m0 / (p2 - 2.0 * p1 + p0);
}

static double? SteffensenAitken(Func<double, double> f, double pinit, double tol, int maxiter)
{
    double p0 = pinit;
    double p = Aitken(f, p0);
    int iter = 1;
    while (Math.Abs(p - p0) > tol && iter < maxiter)
    {
        p0 = p;
        p = Aitken(f, p0);
        iter++;
    }
    // written this way round, a NaN is no answer too
    return Math.Abs(p - p0) <= tol ? p : null;
}

static double DeCasteljau(double c0, double c1, double c2, double t)
{
    double s = 1.0 - t;
    double c01 = s * c0 + t * c1;
    double c12 = s * c1 + t * c2;
    return s * c01 + t * c12;
}

static double XConvexLeftParabola(double t) => DeCasteljau(2.0, -8.0, 2.0, t);

static double YConvexRightParabola(double t) => DeCasteljau(1.0, 2.0, 3.0, t);

static double ImplicitEquation(double x, double y) => 5.0 * x * x + y - 5.0;

static double F(double t) => ImplicitEquation(XConvexLeftParabola(t), YConvexRightParabola(t)) + t;
