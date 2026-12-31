// Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.range, std.typecons;

string zeckendorf(size_t n) {
    if (n == 0)
        return "0";
    auto fibs = recurrence!q{a[n - 1] + a[n - 2]}(1, 2);

    string result;
    foreach_reverse (immutable f; fibs.until!(x => x > n).array) {
        result ~= (f <= n) ? '1' : '0';
        if (f <= n)
            n -= f;
    }

    return result;
}

// The distinct Fibonacci numbers from the first one >= n down to 1.
auto multipliers(int n) {
    auto fibs = recurrence!q{a[n - 1] + a[n - 2]}(1, 2);
    return fibs.until!(x => x >= n)(No.openRight).array.retro;
}

void main() {
    writefln("Fibonacci digit multipliers: [%(%d, %)]", multipliers(20));
    foreach (immutable i; 0 .. 21)
        writefln("%3d: %8s", i, i.zeckendorf);
}
