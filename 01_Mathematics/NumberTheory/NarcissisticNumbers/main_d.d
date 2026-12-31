// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output format (lengths 1 to 8, ascending, each on one line like main_py.py; ulong only, results sorted before printing). See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.conv, std.array;

struct Narcissistics(TNum, uint maxLen) {
    TNum[10] power;
    TNum[maxLen + 1] dsum;
    uint[10] count;
    uint len;
    TNum[] found;

    void checkPerm() {
        uint[10] mout;

        immutable s = dsum[0].text;
        foreach (immutable d; s) {
            immutable c = d - '0';
            if (++mout[c] > count[c])
                return;
        }

        if (s.length == len)
            found ~= dsum[0];
    }

    void narc2(in uint pos, uint d) {
        if (!pos) {
            checkPerm;
            return;
        }

        do {
            dsum[pos - 1] = dsum[pos] + power[d];
            count[d]++;
            narc2(pos - 1, d);
            count[d]--;
        } while (d--);
    }

    void show(in uint n) {
        len = n;
        found = [];
        foreach (immutable i, ref p; power)
            p = TNum(i) ^^ n;
        dsum[n] = 0;
        narc2(n, 9);
        found.sort();
        writef("length %d: ", n);
        foreach (r; found)
            writef("%d ", r);
        writeln;
    }
}

void main() {
    enum maxLength = 8;
    Narcissistics!(ulong, maxLength) narc;
    foreach (immutable i; 1 .. maxLength + 1)
        narc.show(i);
}
