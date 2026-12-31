// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A stateful struct whose method takes one number at a time.
import std::io;
import std::math;

struct StdDev
{
    double sum;
    double sum2;
    double n;
}

fn double StdDev.calculate(StdDev* self, double x)
{
    self.sum += x;
    self.sum2 += x * x;
    self.n += 1.0;
    return math::sqrt(self.sum2 / self.n - (self.sum * self.sum) / (self.n * self.n));
}

// 14 significant digits (D74), plus ".0" on a whole number, like Python's repr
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
    StdDev sd;
    int[*] values = { 2, 4, 4, 4, 5, 5, 7, 9 };
    foreach (value : values)
    {
        double result = sd.calculate((double)value);
        io::printfn("%d, %s", value, fmt(result));
    }
}
