// Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
// Transliterated from main_ts.ts (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

fn String to_fraction(double x)
{
    double tolerance = 0.0;
    double h1 = 1.0;
    double h2 = 0.0;
    double k1 = 0.0;
    double k2 = 1.0;
    double b = x;
    do
    {
        double a = math::floor(b);
        double aux = h1;
        h1 = a * h1 + h2;
        h2 = aux;
        aux = k1;
        k1 = a * k1 + k2;
        k2 = aux;
        b = 1 / (b - a);
    }
    while (math::abs(x - h1 / k1) > x * tolerance);

    return string::tformat("%d/%d", (long)math::round(h1), (long)math::round(k1));
}

fn void main()
{
    double[3] floats = { 0.9054054, 0.518518, 0.75 };
    foreach (d : floats)
    {
        io::printfn("%.7g %s", d, to_fraction(d)); // %s of a double prints 6 digits; %.7g keeps all seven
    }
    String[3] strings = { "0.9054054", "0.518518", "0.75" };
    foreach (s : strings)
    {
        io::printfn("%s %s", s, to_fraction(s.to_double()!!));
    }
}
