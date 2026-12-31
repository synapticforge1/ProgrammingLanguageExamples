// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

// each number rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number
fn String num(double x)
{
    String s = string::tformat("%.14g", x);
    foreach (c : s)
    {
        if (c == '.' || c == 'e') return s;
    }
    return string::tformat("%s.0", s);
}

struct Complex
{
    double r;
    double i;
}

fn String Complex.str(self)
{
    if (self.i == 0.0) return num(self.r);
    if (self.r == 0.0) return string::tformat("%si", num(self.i));
    return string::tformat("%s + %si", num(self.r), num(self.i));
}

struct Equation
{
    double a;
    double b;
    double c;
}

fn String Equation.str(self)
{
    return string::tformat("Equation(%s, %s, %s)", num(self.a), num(self.b), num(self.c));
}

// the two roots as text: "X1,2 = ..." for a double root
fn String Equation.quadratic_roots(self)
{
    double a2 = self.a + self.a;
    double d = self.b * self.b - 4.0 * self.a * self.c; // discriminant
    if (d < 0.0)
    {
        double r = -self.b / a2;
        double i = math::sqrt(-d) / a2;
        Complex x1 = { r, i };
        Complex x2 = { r, -i };
        return string::tformat("X1 = %s, X2 = %s", x1.str(), x2.str());
    }
    // avoid calculating -b +/- sqrt(d), to avoid any
    // subtractive cancellation when it is near zero.
    double r = self.b < 0.0 ? (-self.b + math::sqrt(d)) / a2 : (-self.b - math::sqrt(d)) / a2;
    double r2 = self.c / (self.a * r);
    if (r == r2) return string::tformat("X1,2 = %s", num(r));
    return string::tformat("X1 = %s, X2 = %s", num(r), num(r2));
}

fn void main()
{
    Equation[] equations = {
        { 1.0, 22.0, -1323.0 },   // two distinct real roots
        { 6.0, -23.0, 20.0 },     // with a != 1.0
        { 1.0, -1.0e9, 1.0 },     // with one root near zero
        { 1.0, 2.0, 1.0 },        // one real root (double root)
        { 1.0, 0.0, 1.0 },        // two imaginary roots
        { 1.0, 1.0, 1.0 }         // two complex roots
    };
    foreach (eq : equations)
    {
        io::printfn("%s\n%s", eq.str(), eq.quadratic_roots());
    }
}
