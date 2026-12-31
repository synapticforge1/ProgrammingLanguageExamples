// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

const double PI = 3.141592653589793;

fn double normalize(double angle, double n)
{
    double a = angle;
    while (a <= -n) a += n;
    while (a >= n) a -= n;
    return a;
}

fn double normal_deg(double a) { return normalize(a, 360); }
fn double normal_grad(double a) { return normalize(a, 400); }
fn double normal_mil(double a) { return normalize(a, 6400); }
fn double normal_rad(double a) { return normalize(a, 2 * PI); }
fn double deg_to_grad(double a) { return a * 10 / 9; }
fn double deg_to_mil(double a) { return a * 160 / 9; }
fn double deg_to_rad(double a) { return a * PI / 180; }
fn double grad_to_deg(double a) { return a * 9 / 10; }
fn double grad_to_mil(double a) { return a * 16; }
fn double grad_to_rad(double a) { return a * PI / 200; }
fn double mil_to_deg(double a) { return a * 9 / 160; }
fn double mil_to_grad(double a) { return a / 16; }
fn double mil_to_rad(double a) { return a * PI / 3200; }
fn double rad_to_deg(double a) { return a * 180 / PI; }
fn double rad_to_grad(double a) { return a * 200 / PI; }
fn double rad_to_mil(double a) { return a * 3200 / PI; }
fn double identity(double a) { return a; }

alias Conv = fn double(double);

// Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
// double, its exact error e comes from Dekker's two-product (no fma needed).
fn String fmt(double x)
{
    double a = x < 0 ? -x : x;
    double p = a * 10000.0;
    double c = 134217729.0 * a;
    double ah = c - (c - a);
    double al = a - ah;
    double e = (ah * 10000.0 - p) + al * 10000.0;
    long n = (long)p;
    double t = (p - (double)n) - 0.5;
    if (t > 0 || (t == 0 && e > 0))
    {
        n++;
    }
    else if (t == 0 && e == 0 && n % 2 == 1)
    {
        n++;
    }
    String frac = string::tformat("%04d", (int)(n % 10000));
    int len = 4;
    while (len > 1 && frac[len - 1] == '0') len--;
    return string::tformat("%s%d.%s", x < 0 ? "-" : "", (int)(n / 10000), frac[:len]);
}

fn void main()
{
    double[12] angles = { -2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1000000 };
    String[4] names = { "Degrees", "Gradians", "Mils", "Radians" };
    Conv[4] normal = { &normal_deg, &normal_grad, &normal_mil, &normal_rad };
    Conv[4][4] convert = {
        { &identity, &deg_to_grad, &deg_to_mil, &deg_to_rad },
        { &grad_to_deg, &identity, &grad_to_mil, &grad_to_rad },
        { &mil_to_deg, &mil_to_grad, &identity, &mil_to_rad },
        { &rad_to_deg, &rad_to_grad, &rad_to_mil, &identity }
    };
    io::printfn("%-16s%-16s%-16s%-16s%-16s%-16s%s", "Angle", "Normalized", "Unit", "Degrees", "Gradians", "Mils", "Radians");
    foreach (angle : angles)
    {
        for (int i = 0; i < 4; i++)
        {
            double n = normal[i](angle);
            io::printf("%-16s%-16s%-16s", fmt(angle), fmt(n), names[i]);
            for (int j = 0; j < 4; j++)
            {
                if (j < 3)
                {
                    io::printf("%-16s", fmt(convert[i][j](n)));
                }
                else
                {
                    io::printfn("%s", fmt(convert[i][j](n)));
                }
            }
        }
    }
}
