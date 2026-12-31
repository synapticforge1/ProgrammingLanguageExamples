// Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

// An uncertain number (Imprecise, as the task names it): a value with a one-sigma error (delta). The "C" functions take a plain number.
struct Imprecise
{
    double value;
    double delta;
}

fn Imprecise make(double value, double delta) => { value, math::abs(delta) };

fn Imprecise Imprecise.reciprocal(Imprecise a) => make(1.0 / a.value, a.delta / (a.value * a.value));
fn Imprecise Imprecise.neg(Imprecise a) => make(-a.value, a.delta);
fn Imprecise Imprecise.add(Imprecise a, Imprecise b) => make(a.value + b.value, math::sqrt(a.delta * a.delta + b.delta * b.delta));
fn Imprecise Imprecise.addC(Imprecise a, double c) => make(a.value + c, a.delta);
fn Imprecise Imprecise.sub(Imprecise a, Imprecise b) => a.add(b.neg());
fn Imprecise Imprecise.subC(Imprecise a, double c) => a.addC(-c);

fn Imprecise Imprecise.mul(Imprecise a, Imprecise b)
{
    double f = a.value * b.value;
    double p = a.delta / a.value;
    double q = b.delta / b.value;
    return make(f, f * math::sqrt(p * p + q * q));
}

fn Imprecise Imprecise.mulC(Imprecise a, double c) => make(a.value * c, a.delta * c);
fn Imprecise Imprecise.div(Imprecise a, Imprecise b) => a.mul(b.reciprocal());
fn Imprecise Imprecise.divC(Imprecise a, double c) => make(a.value / c, a.delta / c);

fn Imprecise Imprecise.pow(Imprecise a, double c)
{
    double f = math::pow(a.value, c);
    return make(f, f * c * (a.delta / a.value));
}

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

fn String Imprecise.str(Imprecise a) => string::tformat("I(value=%s, delta=%s)", fmt(a.value), fmt(a.delta));

fn Imprecise distance(Imprecise[2] p1, Imprecise[2] p2)
{
    Imprecise dx = p1[0].sub(p2[0]);
    Imprecise dy = p1[1].sub(p2[1]);
    return dx.pow(2).add(dy.pow(2)).pow(0.5);
}

fn void main()
{
    Imprecise x1 = make(100, 1.1);
    Imprecise x2 = make(200, 2.2);
    Imprecise y1 = make(50, 1.2);
    Imprecise y2 = make(100, 2.3);

    Imprecise[2] p1 = { x1, y1 };
    Imprecise[2] p2 = { x2, y2 };
    io::printn("Distance between points");
    io::printfn("  p1: (%s, %s)", p1[0].str(), p1[1].str());
    io::printfn("  and p2: (%s, %s)", p2[0].str(), p2[1].str());
    io::printfn("  = %s", distance(p1, p2).str());
}
