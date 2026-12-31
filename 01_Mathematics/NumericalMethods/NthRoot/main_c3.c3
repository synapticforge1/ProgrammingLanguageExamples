// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
import std::io;
import std::math;

fn double nth_root(int precision, double n, double x)
{
    double a = x / n;
    double threshold = 1.0 / math::pow(10.0, (double)precision);
    while (true)
    {
        // Newton's method: b = (1/n) * ((n-1)*a + x/(a**(n-1)))
        double b = (1.0 / n) * ((n - 1.0) * a + x / math::pow(a, n - 1.0));
        if (math::abs(a - b) < threshold) return b;
        a = b;
    }
}

fn String root_name(int n)
{
    switch (n)
    {
        case 1: return "identity";
        case 2: return "square root";
        case 3: return "cube root";
        default: return string::tformat("%dth root", n);
    }
}

fn void print_nth_root_table(String header, int[3][] inputs)
{
    io::printn(header);
    for (int i = 0; i < 50; i++) io::print("-");
    io::printn();
    foreach (t : inputs)
    {
        int precision = t[0];
        String desc = string::tformat("%s of %d at precision %d", root_name(t[1]), t[2], precision);
        io::printfn("%-40s -> %.*f", desc, precision, nth_root(precision, t[1], t[2]));
    }
}

fn void main()
{
    int[3][3] inputs = { { 10, 5, 34 }, { 20, 10, 42 }, { 30, 2, 5 } }; // precision, n, x
    print_nth_root_table("Nth Root:", &inputs);
}
