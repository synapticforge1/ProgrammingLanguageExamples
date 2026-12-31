// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 checks an integer division by zero in safe builds only, so the quotient is tested instead (as main_v.v does).
import std::io, std::math;

fn void div_check(double x, double y)
{
    double q = x / y;
    if (math::is_inf(q) || math::is_nan(q))
    {
        io::printn("Attempt to divide by zero");
        return;
    }
    io::printfn("%.1f", q);
}

fn void main()
{
    div_check(0, 40);
    div_check(40, 0);
}
