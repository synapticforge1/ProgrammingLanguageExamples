// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.range, std.algorithm, std.bigint;

enum permutation = (in uint n, in uint k) pure =>
    reduce!q{a * b}(1.BigInt, iota(n - k + 1, n + 1));

enum combination = (in uint n, in uint k) pure =>
    n.permutation(k) / reduce!q{a * b}(1.BigInt, iota(1, k + 1));

void main() {
    foreach (j; 1 .. 12)
        writefln("P(12.0,%s.0) = %s", j, 12.permutation(j));
    foreach (k; iota(10, 60, 10))
        writefln("C(60.0,%s.0) = %s", k, 60.combination(k));
}
