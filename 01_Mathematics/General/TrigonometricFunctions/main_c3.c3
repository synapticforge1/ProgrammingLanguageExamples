// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros
fn String g14(double x)
{
    return string::tformat("%.14g", x);
}

fn void main()
{
    double pi = 4 * math::atan(1.0);
    // Pi / 4 is 45 degrees. All answers should be the same.
    double radians = pi / 4;
    double degrees = 45.0;
    io::printfn("Sine: %s %s", g14(math::sin(radians)), g14(math::sin(degrees * pi / 180)));
    io::printfn("Cosine: %s %s", g14(math::cos(radians)), g14(math::cos(degrees * pi / 180)));
    io::printfn("Tangent: %s %s", g14(math::tan(radians)), g14(math::tan(degrees * pi / 180)));
    double temp = math::asin(math::sin(radians));
    io::printfn("Arcsine: %s %s", g14(temp), g14(temp * 180 / pi));
    temp = math::acos(math::cos(radians));
    io::printfn("Arccosine: %s %s", g14(temp), g14(temp * 180 / pi));
    temp = math::atan(math::tan(radians));
    io::printfn("Arctangent: %s %s", g14(temp), g14(temp * 180 / pi));
}
