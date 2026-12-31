// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module infinity;
import std::io;
import std::math;

fn String tf(bool b) => b ? "true" : "false";

fn void show(double x)
{
    io::printn(tf(math::is_inf(x)));
    io::printn(tf(!math::is_inf(x) && x == x));
    io::printfn("%s %s", tf(x < 0), tf(x > 0));
}

fn void main()
{
    double p = double::inf;
    show(p);
    show(-p);
}
