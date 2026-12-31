// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Transliterated from main_cs.cs (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).
import std.stdio;
import std.bigint;
import std.array : replace, array;
import std.conv : to;
import std.string : rightJustify;
import std.typecons : Tuple, tuple;

enum string E = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351";

BigInt pow10(int n) {
    BigInt r = 1;
    foreach (i; 0 .. n) r *= 10;
    return r;
}

// num / den with 16 decimals, half up
string ratio16(BigInt num, BigInt den) {
    bool neg = (num < 0) != (den < 0);
    BigInt d = den < 0 ? -den : den;
    BigInt a = num < 0 ? -num : num;
    BigInt q = (a * pow10(16) * 2 + d) / (d * 2);
    string t = q.toDecimalString().rightJustify(17, '0');
    return (neg && q != 0 ? "-" : "") ~ t[0 .. $ - 16] ~ "." ~ t[$ - 16 .. $];
}

void wrongConvergence() {
    // v(n) = N(n) / N(n-1) with N(k+1) = 111 N(k) - 1130 N(k-1) + 3000 N(k-2): the same sequence, in exact integers
    BigInt[101] nn;
    nn[0] = 1;
    nn[1] = 2;
    nn[2] = -8;
    foreach (k; 3 .. 101)
        nn[k] = 111 * nn[k - 1] - 1130 * nn[k - 2] + 3000 * nn[k - 3];
    foreach (n; [3, 4, 5, 6, 7, 8, 20, 30, 50, 100])
        writefln("%4d -> %s", n, ratio16(nn[n], nn[n - 1]));
    writeln();
}

// value = m / 10^s, rounded to 500 significant digits, half to even
Tuple!(BigInt, int) round500(BigInt m, int s) {
    while (true) {
        BigInt mag = m < 0 ? -m : m;
        int d = cast(int) mag.toDecimalString().length;
        if (d <= 500) return tuple(m, s);
        int k = d - 500;
        BigInt p = pow10(k);
        BigInt q = mag / p;
        BigInt r = mag - q * p;
        auto c = (r * 2).opCmp(p);
        if (c > 0 || (c == 0 && (q % 2) != 0)) q += 1;
        m = m < 0 ? -q : q;
        s -= k;
    }
}

string balance(int years) {
    string digits = E.replace(".", "");
    int s0 = cast(int) digits.length - 1;
    auto ms = round500(BigInt(digits) - pow10(s0), s0);
    foreach (year; 1 .. years + 1) {
        ms = round500(ms[0] * year, ms[1]);
        ms = round500(ms[0] - pow10(ms[1]), ms[1]);
    }
    return ratio16(ms[0], pow10(ms[1]));
}

void chaoticBankSociety() {
    writeln("Bank balance after 25 years =  ", balance(25));
    writeln();
    for (int year = 200; year <= 255; year += 5)
        writeln(year, " -> ", balance(year));
    writeln();
}

void siegfriedRump() {
    BigInt a = 77617, b = 33096;
    BigInt a2 = a * a, b2 = b * b, b4 = b2 * b2, b6 = b4 * b2, b8 = b4 * b4;
    // 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4
    BigInt clause1 = b6 * 1335 / 4;
    BigInt clause2 = a2 * (11 * a2 * b2 - b6 - 121 * b4 - 2);
    BigInt clause3 = b8 * 11 / 2;
    BigInt twoB = 2 * b;
    // the three integer clauses plus a / (2b), over the denominator 2b
    BigInt num = (clause1 + clause2 + clause3) * twoB + a;
    writeln("rump(77617, 33096) =  ", ratio16(num, twoB));
}

void main() {
    wrongConvergence();
    chaoticBankSociety();
    siegfriedRump();
}
