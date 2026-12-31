// Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The 10 printed decimals are the stable ones: reciprocal differences magnify rounding, so later ones depend on the math library (D74).
using System;
using System.Globalization;
using System.Linq;

// Note (.NET): number formats follow the system's language (0,500 on a German one), so the invariant culture fixes the decimal point.
CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;

// task 1: build 32 row trig table
double[] xVal = Enumerable.Range(0, 32).Select(i => i * 0.05).ToArray();
double[] tSin = xVal.Select(Math.Sin).ToArray();
double[] tCos = xVal.Select(Math.Cos).ToArray();
double[] tTan = xVal.Select(Math.Tan).ToArray();

// task 2: define inverses
var iSin = ThieleInterpolator(tSin, xVal);
var iCos = ThieleInterpolator(tCos, xVal);
var iTan = ThieleInterpolator(tTan, xVal);

// task 3: demonstrate identities
Console.WriteLine((6 * iSin(0.5)).ToString("F10"));
Console.WriteLine((3 * iCos(0.5)).ToString("F10"));
Console.WriteLine((4 * iTan(1.0)).ToString("F10"));

static Func<double, double> ThieleInterpolator(double[] x, double[] y)
{
    int n = y.Length;
    double[][] ρ = y.Select((yi, i) => Enumerable.Repeat(yi, n - i).ToArray()).ToArray();
    for (int i = 0; i < n - 1; i++)
        ρ[i][1] = (x[i] - x[i + 1]) / (ρ[i][0] - ρ[i + 1][0]);
    for (int i = 2; i < n; i++)
        for (int j = 0; j < n - i; j++)
            ρ[j][i] = (x[j] - x[j + i]) / (ρ[j][i - 1] - ρ[j + 1][i - 1]) + ρ[j + 1][i - 2];
    double[] ρ0 = ρ[0];

    return xin =>
    {
        double a = 0.0;
        for (int i = n - 1; i > 1; i--)
            a = (xin - x[i - 1]) / (ρ0[i] - ρ0[i - 2] + a);
        return y[0] + (xin - x[0]) / (ρ0[1] + a);
    };
}
