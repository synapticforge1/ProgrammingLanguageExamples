// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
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

fn double hypotenuse(double leg, double other_leg)
{
    return math::sqrt(leg * leg + other_leg * other_leg);
}

struct Vec
{
    double slope;
    double length;
}

fn double Vec.angle(Vec* self) => math::atan(self.slope);
fn double Vec.x(Vec* self) => self.length * math::sin(self.angle());
fn double Vec.y(Vec* self) => self.length * math::cos(self.angle());

fn Vec Vec.add(Vec* self, Vec other)
{
    double new_x = self.x() + other.x();
    double new_y = self.y() + other.y();
    return { new_y / new_x, hypotenuse(new_x, new_y) };
}

fn Vec Vec.neg(Vec* self) => { self.slope, -self.length };

fn Vec Vec.sub(Vec* self, Vec other) => self.add(other.neg());

fn Vec Vec.mul(Vec* self, double scalar) => { self.slope, self.length * scalar };

fn Vec Vec.div(Vec* self, double scalar) => self.mul(1 / scalar);

fn void show(Vec v)
{
    io::printfn("Vector(slope=%s, length=%s)", fmt(v.slope), fmt(v.length));
}

fn void main()
{
    Vec v1 = { 1, 1 };

    io::printn("Pretty print:");
    show(v1);
    io::printn("");

    io::printn("Addition:");
    Vec v2 = v1.add(v1);
    show(v2);
    io::printn("");

    io::printn("Subtraction:");
    show(v2.sub(v1));
    io::printn("");

    io::printn("Multiplication:");
    show(v1.mul(2));
    io::printn("");

    io::printn("Division:");
    show(v2.div(2));
}
