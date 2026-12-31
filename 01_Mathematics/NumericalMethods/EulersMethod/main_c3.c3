// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

alias Deriv = fn double(double, double);

fn void euler(Deriv f, double y0, double a, double b, double h)
{
    double t = a;
    double y = y0;
    while (t <= b)
    {
        io::printfn("%6.3f %6.3f", t, y);
        t += h;
        y += h * f(t, y);
    }
}

fn double newtoncooling(double time, double temp)
{
    return -0.07 * (temp - 20);
}

fn void main()
{
    euler(&newtoncooling, 100, 0, 100, 10);
}
