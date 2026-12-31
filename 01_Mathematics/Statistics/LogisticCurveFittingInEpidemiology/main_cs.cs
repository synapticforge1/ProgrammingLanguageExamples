// Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Globalization;

const double K = 7.8e9;
const int n0 = 27;
double[] actual = {
    27, 27, 27, 44, 44, 59, 59, 59, 59, 59, 59, 59, 59, 60, 60,
    61, 61, 66, 83, 219, 239, 392, 534, 631, 897, 1350, 2023, 2820,
    4587, 6067, 7823, 9826, 11946, 14554, 17372, 20615, 24522, 28273,
    31491, 34933, 37552, 40540, 43105, 45177, 60328, 64543, 67103,
    69265, 71332, 73327, 75191, 75723, 76719, 77804, 78812, 79339,
    80132, 80995, 82101, 83365, 85203, 87024, 89068, 90664, 93077,
    95316, 98172, 102133, 105824, 109695, 114232, 118610, 125497,
    133852, 143227, 151367, 167418, 180096, 194836, 213150, 242364,
    271106, 305117, 338133, 377918, 416845, 468049, 527767, 591704,
    656866, 715353, 777796, 851308, 928436, 1000249, 1082054, 1174652
};

double F(double r)
{
    double sq = 0;
    for (int i = 0; i < actual.Length; ++i)
    {
        double eri = Math.Exp(r * i);
        double guess = (n0 * eri) / (1 + n0 * (eri - 1) / K);
        double diff = guess - actual[i];
        sq += diff * diff;
    }
    return sq;
}

double Solve(Func<double, double> fn, double guess = 0.5, double epsilon = 0)
{
    double f0 = fn(guess), factor = 2;
    for (double delta = guess != 0 ? guess : 1; delta > epsilon && guess != guess - delta; delta *= factor)
    {
        double nf = fn(guess - delta);
        if (nf < f0)
        {
            f0 = nf;
            guess -= delta;
        }
        else
        {
            nf = fn(guess + delta);
            if (nf < f0)
            {
                f0 = nf;
                guess += delta;
            }
            else
            {
                factor = 0.5;
            }
        }
    }
    return guess;
}

// the variance of the residuals, F(r) / (Length - 1), divided by the sum of the squared slopes d guess / d r
double Covariance(double r)
{
    double slopes = 0;
    for (int i = 0; i < actual.Length; ++i)
    {
        double eri = Math.Exp(r * i);
        double denom = 1 + n0 * (eri - 1) / K;
        double slope = n0 * i * eri * (1 - n0 / K) / (denom * denom);
        slopes += slope * slope;
    }
    return F(r) / (actual.Length - 1) / slopes;
}

double r = Solve(F);
double R0 = Math.Exp(12 * r);
// Note (.NET): number formats follow the system's language (0,500 on a German one), so the invariant culture fixes the
// decimal point; the "e3" format writes three exponent digits (e-008), so a custom format asks for two.
var inv = CultureInfo.InvariantCulture;
Console.WriteLine(string.Format(inv, "The r for the world Covid-19 data is: [{0:F8}] , with covariance of [[{1:0.000e+00}]]", r, Covariance(r)));
Console.WriteLine(string.Format(inv, "The calculated R0 is then [{0:F7}]", R0));
