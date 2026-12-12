// Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the standard library (the permutations2 module is not shipped; std.algorithm.nextPermutation replaces it) and the shared output format. See ATTRIBUTION.md.
import std.stdio, std.math, std.algorithm, std.array;

void main() {
    // floor order, bottom to top: s[i] is the tenant living on floor i + 1
    auto names = ["Baker", "Cooper", "Fletcher", "Miller", "Smith"];
    auto perm = names.dup; // already sorted, so nextPermutation visits all 120 orders
    do {
        auto s = perm;
        if (s.countUntil("Baker") != 4 && s.countUntil("Cooper") != 0 &&
            s.countUntil("Fletcher") != 0 && s.countUntil("Fletcher") != 4 &&
            s.countUntil("Miller") > s.countUntil("Cooper") &&
            abs(s.countUntil("Smith") - s.countUntil("Fletcher")) != 1 &&
            abs(s.countUntil("Cooper") - s.countUntil("Fletcher")) != 1) {
            foreach (n; names)
                writeln(n, " ", s.countUntil(n) + 1);
        }
    } while (perm.nextPermutation);
}
