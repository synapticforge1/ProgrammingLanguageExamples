// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared test data and output (one core.thread Thread per number, as in its second program). See ATTRIBUTION.md.
import std.stdio, std.math, std.algorithm, core.thread;

// Each thread factorises one number by trial division and keeps the factors found in order.
final class MinFactor : Thread {
    private immutable ulong num;
    private ulong[] fac;
    private ulong minFac;

    this(in ulong n) {
        super(&run);
        num = n;
    }

    @property ulong number() const pure nothrow { return num; }
    @property ulong minFactor() const pure nothrow { return minFac; }
    @property const(ulong[]) factors() const pure nothrow { return fac; }

    private void run() {
        ulong n = num;
        ulong limit = cast(ulong)(1 + double(n).sqrt);
        if (n % 2 == 0) {
            while (n % 2 == 0) {
                fac ~= 2;
                n /= 2;
            }
            limit = cast(ulong)(1 + double(n).sqrt);
        }
        for (ulong divi = 3; divi < limit; divi += 2) {
            if (n == 1)
                break;
            if ((n % divi) == 0) {
                while ((n > 1) && ((n % divi) == 0)) {
                    fac ~= divi;
                    n /= divi;
                }
                limit = cast(ulong)(1 + double(n).sqrt);
            }
        }
        if (n > 1)
            fac ~= n;
        minFac = fac[0];
    }
}

void main() {
    immutable ulong[] numbers = [
        112_272_537_195_293UL, 112_582_718_962_171UL, 112_272_537_095_293UL,
        115_280_098_190_773UL, 115_797_840_077_099UL, 1_099_726_829_285_419UL];

    MinFactor[] threads;
    foreach (n; numbers)
        threads ~= new MinFactor(n);
    foreach (t; threads)
        t.start;
    foreach (t; threads)
        t.join;

    writeln("For these numbers:");
    foreach (n; numbers)
        writeln(n);

    // Results are read in input order, so the output does not depend on which thread finishes first.
    auto best = threads[0];
    foreach (t; threads[1 .. $])
        if (t.minFactor > best.minFactor || (t.minFactor == best.minFactor && t.number > best.number))
            best = t;

    writefln("The one with the largest minimum prime factor is %d:", best.number);
    writefln("All its prime factors in order are: %s", best.factors);
}
