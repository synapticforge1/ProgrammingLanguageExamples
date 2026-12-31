// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio, std.format, std.math;

void main() {
    double oldPhi = 1.0, phi = 1.0, limit = 1e-5;
    int iters = 0;
    while (true) {
        phi = 1.0 + 1.0 / oldPhi;
        iters++;
        if (abs(phi - oldPhi) <= limit) break;
        oldPhi = phi;
    }
    // phi and the error with %.14g: 14 significant digits (D74)
    writeln("Final value of phi : ", format("%.14g", phi));
    double actualPhi = (1.0 + sqrt(5.0)) / 2.0;
    writeln("Number of iterations : ", iters);
    writeln("Error (approx) : ", format("%.14g", phi - actualPhi));
}
