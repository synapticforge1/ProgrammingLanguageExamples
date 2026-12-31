// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.string : format, leftJustify;

enum double PI = 3.141592653589793;

double normalize(double angle, double n) {
    double a = angle;
    while (a <= -n) a += n;
    while (a >= n) a -= n;
    return a;
}

double normalDeg(double a) { return normalize(a, 360); }
double normalGrad(double a) { return normalize(a, 400); }
double normalMil(double a) { return normalize(a, 6400); }
double normalRad(double a) { return normalize(a, 2 * PI); }
double degToGrad(double a) { return a * 10 / 9; }
double degToMil(double a) { return a * 160 / 9; }
double degToRad(double a) { return a * PI / 180; }
double gradToDeg(double a) { return a * 9 / 10; }
double gradToMil(double a) { return a * 16; }
double gradToRad(double a) { return a * PI / 200; }
double milToDeg(double a) { return a * 9 / 160; }
double milToGrad(double a) { return a / 16; }
double milToRad(double a) { return a * PI / 3200; }
double radToDeg(double a) { return a * 180 / PI; }
double radToGrad(double a) { return a * 200 / PI; }
double radToMil(double a) { return a * 3200 / PI; }
double identity(double a) { return a; }

// Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
// double, its exact error e comes from Dekker's two-product (no fma needed).
string fmt(double x) {
    double a = x < 0 ? -x : x;
    double p = a * 10000.0;
    double c = 134217729.0 * a;
    double ah = c - (c - a);
    double al = a - ah;
    double e = (ah * 10000.0 - p) + al * 10000.0;
    long n = cast(long) p;
    double t = (p - cast(double) n) - 0.5;
    if (t > 0 || (t == 0 && e > 0)) {
        n++;
    } else if (t == 0 && e == 0 && n % 2 == 1) {
        n++;
    }
    string frac = format("%04d", n % 10000);
    while (frac.length > 1 && frac[$ - 1] == '0') frac = frac[0 .. $ - 1];
    return format("%s%d.%s", x < 0 ? "-" : "", n / 10000, frac);
}

string pad(string s) { return leftJustify(s, 16); }

void main() {
    double[12] angles = [-2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1000000];
    string[4] names = ["Degrees", "Gradians", "Mils", "Radians"];
    double function(double)[4] normal = [&normalDeg, &normalGrad, &normalMil, &normalRad];
    double function(double)[4][4] convert = [
        [&identity, &degToGrad, &degToMil, &degToRad],
        [&gradToDeg, &identity, &gradToMil, &gradToRad],
        [&milToDeg, &milToGrad, &identity, &milToRad],
        [&radToDeg, &radToGrad, &radToMil, &identity]];
    writeln(pad("Angle") ~ pad("Normalized") ~ pad("Unit") ~ pad("Degrees") ~ pad("Gradians") ~ pad("Mils") ~ "Radians");
    foreach (angle; angles) {
        foreach (i; 0 .. 4) {
            double n = normal[i](angle);
            string line = pad(fmt(angle)) ~ pad(fmt(n)) ~ pad(names[i]);
            foreach (j; 0 .. 4) {
                string s = fmt(convert[i][j](n));
                line ~= j < 3 ? pad(s) : s;
            }
            writeln(line);
        }
    }
}
