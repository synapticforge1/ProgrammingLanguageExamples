// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

// C3 function types are plain pointers, with no captured state, so compose returns a small struct holding f and g.
alias RealFn = fn double(double);

struct Composed
{
    RealFn f;
    RealFn g;
}

fn Composed compose(RealFn f, RealFn g)
{
    return { f, g };
}

fn double Composed.call(self, double x)
{
    return self.f(self.g(x));
}

fn double cube(double x) => math::pow(x, 3.0);
fn double cuberoot(double x) => math::pow(x, 1.0 / 3.0);
fn double sin_(double x) => math::sin(x);
fn double asin_(double x) => math::asin(x);
fn double cos_(double x) => math::cos(x);
fn double acos_(double x) => math::acos(x);

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros
fn String shortest(double x)
{
    return string::tformat("%.14g", x);
}

fn void main()
{
    Composed[3] fs = {
        compose(&sin_, &asin_),
        compose(&cos_, &acos_),
        compose(&cube, &cuberoot),
    };
    io::print("[");
    foreach (i, f : fs)
    {
        if (i > 0) io::print(", ");
        io::print(shortest(f.call(0.5)));
    }
    io::printn("]");
}
