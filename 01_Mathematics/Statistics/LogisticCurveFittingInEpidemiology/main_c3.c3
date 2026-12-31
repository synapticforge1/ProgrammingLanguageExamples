// Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

const double K = 7.8e9;
const int N0 = 27;
const double[*] ACTUAL = {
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

alias Func = fn double(double);

fn double f(double r)
{
    double sq = 0;
    for (int i = 0; i < ACTUAL.len; i++)
    {
        double eri = math::exp(r * i);
        double guess = (N0 * eri) / (1 + N0 * (eri - 1) / K);
        double diff = guess - ACTUAL[i];
        sq += diff * diff;
    }
    return sq;
}

fn double solve(Func func, double guess = 0.5, double epsilon = 0)
{
    double delta = guess != 0 ? guess : 1;
    double f0 = func(guess);
    double factor = 2;
    for (; delta > epsilon && guess != guess - delta; delta *= factor)
    {
        double nf = func(guess - delta);
        if (nf < f0)
        {
            f0 = nf;
            guess -= delta;
        }
        else
        {
            nf = func(guess + delta);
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

// the variance of the residuals, f(r) / (len - 1), divided by the sum of the squared slopes d guess / d r
fn double covariance(double r)
{
    double slopes = 0;
    for (int i = 0; i < ACTUAL.len; i++)
    {
        double eri = math::exp(r * i);
        double denom = 1 + N0 * (eri - 1) / K;
        double slope = N0 * (double)i * eri * (1 - N0 / K) / (denom * denom);
        slopes += slope * slope;
    }
    return f(r) / (double)(ACTUAL.len - 1) / slopes;
}

fn void main()
{
    double r = solve(&f);
    double r0 = math::exp(12 * r);
    io::printfn("The r for the world Covid-19 data is: [%.8f] , with covariance of [[%.3e]]", r, covariance(r));
    io::printfn("The calculated R0 is then [%.7f]", r0);
}
