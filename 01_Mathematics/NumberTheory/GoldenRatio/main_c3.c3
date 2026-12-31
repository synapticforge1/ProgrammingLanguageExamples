// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

fn void main()
{
    double old_phi = 1.0;
    double phi = 1.0;
    int iters = 0;
    double limit = 1e-5;
    while (true)
    {
        phi = 1.0 + 1.0 / old_phi;
        iters++;
        if (math::abs(phi - old_phi) <= limit) break;
        old_phi = phi;
    }
    // phi and the error with %.14g: 14 significant digits (D74)
    io::printfn("Final value of phi : %s", string::tformat("%.14g", phi));
    double actual_phi = (1.0 + math::sqrt(5.0)) / 2.0;
    io::printfn("Number of iterations : %d", iters);
    io::printfn("Error (approx) : %s", string::tformat("%.14g", phi - actual_phi));
}
