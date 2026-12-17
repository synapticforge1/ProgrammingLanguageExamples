// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Linq;

Func<double, double> sinAsin = Composer<double, double, double>.Compose(Math.Sin, Math.Asin);
Func<double, double> cosAcos = Composer<double, double, double>.Compose(Math.Cos, Math.Acos);
Func<double, double> cubeRoot = Composer<double, double, double>.Compose(cube, cuberoot);
Func<double, double>[] fs = { sinAsin, cosAcos, cubeRoot };
Console.WriteLine("[" + string.Join(", ", fs.Select(f => f(0.5).ToString("G14", System.Globalization.CultureInfo.InvariantCulture))) + "]");

static double cube(double x) { return Math.Pow(x, 3.0); }
static double cuberoot(double x) { return Math.Pow(x, 1.0 / 3.0); }

class Composer<A, B, C>
{
    public static Func<C, A> Compose(Func<B, A> a, Func<C, B> b)
    {
        return delegate(C i) { return a(b(i)); };
    }
}
