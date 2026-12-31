// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn double f(double x)
{
    return x * x * x - 3.0 * x * x + 2.0 * x;
}

fn void main()
{
    double step = 1.0e-3;
    double x = -1.0;
    bool s = f(x) > 0.0;

    while (x <= 3.0)
    {
        double value = f(x);
        if (value == 0.0)
        {
            io::printfn("Root found at %e", x);
        }
        else if ((value > 0.0) != s)
        {
            io::printfn("Root found near %e", x);
        }
        s = value > 0.0;
        x += step;
    }
}
