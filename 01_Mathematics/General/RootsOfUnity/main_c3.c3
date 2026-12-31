// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number
fn String fmt(double x)
{
    String s = string::tformat("%.14g", x);
    foreach (c : s)
    {
        if (c == '.' || c == 'e') return s;
    }
    return string::tformat("%s.0", s);
}

fn void main()
{
    for (int n = 1; n <= 5; n++)
    {
        io::print("[1");
        for (int k = 1; k < n; k++)
        {
            double a = (double)(k * 2) * math::PI / (double)n;
            double r = math::cos(a);
            double i = math::sin(a);
            if (math::abs(r) < 1e-6) r = 0.0;
            if (math::abs(i) < 1e-6) i = 0.0;
            if (i == 0.0)
            {
                io::printf(", %s", fmt(r));
            }
            else if (r == 0.0)
            {
                io::printf(", %si", fmt(i));
            }
            else
            {
                io::printf(", %s + %si", fmt(r), fmt(i));
            }
        }
        io::printn("]");
    }
}
