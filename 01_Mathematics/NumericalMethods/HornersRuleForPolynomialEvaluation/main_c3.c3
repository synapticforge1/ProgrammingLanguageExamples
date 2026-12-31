// Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int horner(int[] coeffs, int x)
{
    int acc = 0;
    foreach_r (c : coeffs)
    {
        acc = acc * x + c;
    }
    return acc;
}

fn void main()
{
    int[*] coeffs = { -19, 7, -4, 6 };
    io::printfn("%d", horner(&coeffs, 3));
}
