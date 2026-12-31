// Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

alias Ifctn = fn double(double);

// Numerical integration method
fn double simpson3_8(Ifctn f, double a, double b, int n)
{
    double h = (b - a) / n;
    double h1 = h / 3.0;
    double sum = f(a) + f(b);

    for (int j = 3 * n - 1; j > 0; j--)
    {
        double l1 = j % 3 != 0 ? 3.0 : 2.0;
        sum += l1 * f(a + h1 * j);
    }
    return h * sum / 8.0;
}

const int A = 12;
double[A] coefs;
bool coefs_ready;

fn double gamma_spouge(double z)
{
    double a = A;

    if (!coefs_ready)
    {
        double k1_factrl = 1.0;
        coefs[0] = math::sqrt(2.0 * math::PI);
        for (int k = 1; k < A; k++)
        {
            coefs[k] = math::exp(a - k) * math::pow(a - k, k - 0.5) / k1_factrl;
            k1_factrl *= -(double)k;
        }
        coefs_ready = true;
    }

    double accum = coefs[0];
    for (int k = 1; k < A; k++)
    {
        accum += coefs[k] / (z + k);
    }
    accum *= math::exp(-(z + a)) * math::pow(z + a, z + 0.5);
    return accum / z;
}

double aa1;

fn double f0(double t)
{
    return math::pow(t, aa1) * math::exp(-t);
}

fn double gamma_incomplete_q(double a, double x)
{
    double h = 1.5e-2;  // approximate integration step size

    // this cuts off the tail of the integration to speed things up
    aa1 = a - 1;
    double y = aa1;
    while (f0(y) * (x - y) > 2.0e-8 && y < x) y += 0.4;
    if (y > x) y = x;

    return 1.0 - simpson3_8(&f0, 0, y, (int)(y / h)) / gamma_spouge(a);
}

fn double chi2_uniform_distance(double[] ds)
{
    double expected = 0.0;
    double sum = 0.0;

    foreach (d : ds) expected += d;
    expected /= (double)ds.len;

    foreach (d : ds)
    {
        double x = d - expected;
        sum += x * x;
    }
    return sum / expected;
}

fn double chi2_probability(int dof, double distance)
{
    return gamma_incomplete_q(0.5 * dof, 0.5 * distance);
}

fn bool chi_is_uniform(double[] dset, double significance)
{
    int dof = (int)dset.len - 1;
    double dist = chi2_uniform_distance(dset);
    return chi2_probability(dof, dist) > significance;
}

fn void main()
{
    double[5][2] dsets = {
        { 199809, 200665, 199607, 200270, 199649 },
        { 522573, 244456, 139979, 71531, 21461 },
    };

    foreach (&ds : dsets)
    {
        io::print("Data set: [");
        foreach (l, d : *ds)
        {
            io::printf("%s%d", l > 0 ? ", " : "", (int)d);
        }
        io::printn("]");
        double dist = chi2_uniform_distance(ds);
        int dof = ds.len - 1;
        io::printfn("dof: %d distance: %.4f", dof, dist);
        double prob = chi2_probability(dof, dist);
        io::printfn("probability: %.4f", prob);
        io::printfn("uniform?  %s", chi_is_uniform(ds, 0.05) ? "Yes" : "No");
    }
}
