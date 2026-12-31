// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).
#include <cstdio>
#include <string>
#include <vector>

// unsigned big integer: decimal digits, least significant first, no leading zeros (empty is zero)
struct Big {
    std::vector<int> d;

    static Big of(long v) {
        Big a;
        while (v > 0) {
            a.d.push_back((int)(v % 10));
            v /= 10;
        }
        return a;
    }
    static Big from_str(const std::string &s) {
        Big a;
        for (int i = (int)s.size() - 1; i >= 0; i--) a.d.push_back(s[i] - '0');
        a.trim();
        return a;
    }
    static Big pow10(int s) {
        Big a;
        a.d.assign(s + 1, 0);
        a.d[s] = 1;
        return a;
    }
    void trim() {
        while (!d.empty() && d.back() == 0) d.pop_back();
    }
    int len() const { return (int)d.size(); }
    void mul_small(long k) {
        long carry = 0;
        for (auto &x : d) {
            long v = x * k + carry;
            x = (int)(v % 10);
            carry = v / 10;
        }
        while (carry > 0) {
            d.push_back((int)(carry % 10));
            carry /= 10;
        }
    }
    int cmp(const Big &b) const {
        if (len() != b.len()) return len() < b.len() ? -1 : 1;
        for (int i = len() - 1; i >= 0; i--)
            if (d[i] != b.d[i]) return d[i] < b.d[i] ? -1 : 1;
        return 0;
    }
    void add(const Big &b) {
        size_t n = std::max(d.size(), b.d.size());
        d.resize(n, 0);
        int carry = 0;
        for (size_t i = 0; i < n; i++) {
            int v = d[i] + (i < b.d.size() ? b.d[i] : 0) + carry;
            d[i] = v % 10;
            carry = v / 10;
        }
        if (carry) d.push_back(carry);
    }
    // this -= b, requires this >= b
    void sub(const Big &b) {
        int borrow = 0;
        for (size_t i = 0; i < d.size(); i++) {
            int v = d[i] - (i < b.d.size() ? b.d[i] : 0) - borrow;
            borrow = v < 0;
            d[i] = v < 0 ? v + 10 : v;
        }
        trim();
    }
    // drops the k lowest digits
    void shr(int k) {
        if (k >= len()) d.clear();
        else d.erase(d.begin(), d.begin() + k);
    }
};

// num / den with 16 decimals, half up (num, den > 0)
static std::string div16(const Big &num, const Big &den) {
    Big r = num;
    int q0 = 0;
    while (r.cmp(den) >= 0) {
        r.sub(den);
        q0++;
    }
    int f[17];
    for (int i = 0; i < 17; i++) {
        r.mul_small(10);
        int d = 0;
        while (r.cmp(den) >= 0) {
            r.sub(den);
            d++;
        }
        f[i] = d;
    }
    if (f[16] >= 5) {
        int i = 15;
        while (i >= 0 && f[i] == 9) f[i--] = 0;
        if (i >= 0) f[i]++;
        else q0++;
    }
    std::string out = std::to_string(q0) + ".";
    for (int i = 0; i < 16; i++) out += (char)('0' + f[i]);
    return out;
}

static void pathologicalSeries() {
    // v(n) = M(n) / M(n-1) with M(k+1) = 111 M(k) - 1130 M(k-1) + 3000 M(k-2): the same sequence, in exact integers
    // (M(k) = -N(k) for k >= 2, where N(0) = 1, N(1) = 2, N(2) = -8; M(2), M(3), M(4) = 8, 148, 1388)
    std::vector<Big> m(101);
    m[2] = Big::of(8);
    m[3] = Big::of(148);
    m[4] = Big::of(1388);
    for (int k = 4; k < 100; k++) {
        Big t = m[k - 2];
        t.mul_small(3000);
        m[k + 1] = m[k];
        m[k + 1].mul_small(111);
        m[k + 1].add(t);
        t = m[k - 1];
        t.mul_small(1130);
        m[k + 1].sub(t);
    }
    for (int n : {3, 4, 5, 6, 7, 8, 20, 30, 50, 100})
        std::printf("%4d -> %s\n", n, div16(m[n], m[n - 1]).c_str());
    std::printf("\n");
}

static const std::string E = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351";

// value = m / 10^s, rounded to 500 significant digits, half to even
static void round500(Big &m, int &s) {
    if (m.len() <= 500) return;
    int k = m.len() - 500;
    int c;
    if (m.d[k - 1] != 5) {
        c = m.d[k - 1] > 5 ? 1 : -1;
    } else {
        c = 0;
        for (int i = 0; i < k - 1; i++)
            if (m.d[i] != 0) c = 1;
    }
    m.shr(k);
    s -= k;
    if (c > 0 || (c == 0 && (m.d[0] & 1))) {
        m.add(Big::of(1));
        if (m.len() > 500) {
            m.shr(1);
            s -= 1;
        }
    }
}

// the balance after the given years as 16-decimal text
static std::string balance(int years) {
    std::string digits;
    for (char ch : E)
        if (ch != '.') digits += ch;
    int s = (int)digits.size() - 1;
    bool neg = false;
    Big m = Big::from_str(digits);
    m.sub(Big::pow10(s));
    round500(m, s);
    for (int year = 1; year <= years; year++) {
        m.mul_small(year);
        round500(m, s);
        Big p = Big::pow10(s);
        if (!neg) {
            if (m.cmp(p) >= 0) {
                m.sub(p);
            } else {
                p.sub(m);
                m = p;
                neg = true;
            }
        } else {
            m.add(p);
        }
        round500(m, s);
    }
    // 16 decimals, half up: digits above s - 16, plus one when digit s - 17 is 5 or more
    bool round_up = (s - 17 < m.len() && m.d[s - 17] >= 5);
    m.shr(s - 16);
    if (round_up) m.add(Big::of(1));
    std::string out;
    if (neg && m.len() > 0) out += '-';
    int total = std::max(m.len(), 17);
    for (int i = total - 1; i >= 0; i--) {
        out += (char)('0' + (i < m.len() ? m.d[i] : 0));
        if (i == 16) out += '.';
    }
    return out;
}

static void chaoticBankSociety() {
    std::printf("Bank balance after 25 years =  %s\n\n", balance(25).c_str());
    for (int year = 200; year <= 255; year += 5)
        std::printf("%d -> %s\n", year, balance(year).c_str());
    std::printf("\n");
}

static void siegfriedRump() {
    // 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4: 333.75 b^6 = 1335 (b/4) b^5, 5.5 b^8 = 11 (b/2) b^7
    // pos = 333.75 b^6 + 11 a^4 b^2 + 5.5 b^8, neg = a^2 (b^6 + 121 b^4 + 2); pos - neg = -2 here
    long a = 77617, b = 33096;
    Big pos = Big::of(1335 * (b / 4));
    for (int i = 0; i < 5; i++) pos.mul_small(b);
    Big t = Big::of(11 * (b / 2));
    for (int i = 0; i < 7; i++) t.mul_small(b);
    pos.add(t);
    t = Big::of(11);
    for (int i = 0; i < 4; i++) t.mul_small(a);
    for (int i = 0; i < 2; i++) t.mul_small(b);
    pos.add(t);
    Big neg = Big::of(1);  // b^6
    for (int i = 0; i < 6; i++) neg.mul_small(b);
    t = Big::of(121);
    for (int i = 0; i < 4; i++) t.mul_small(b);
    neg.add(t);
    neg.add(Big::of(2));
    neg.mul_small(a);
    neg.mul_small(a);
    // r = neg - pos, so the integer clauses sum to -r and f = -r + a / (2b) = (a - r 2b) / (2b)
    neg.sub(pos);
    neg.mul_small(2 * b);
    Big av = Big::of(a), den = Big::of(2 * b);
    if (neg.cmp(av) >= 0) {
        neg.sub(av);
        std::printf("rump(77617, 33096) =  -%s\n", div16(neg, den).c_str());
    } else {
        av.sub(neg);
        std::printf("rump(77617, 33096) =  %s\n", div16(av, den).c_str());
    }
}

int main() {
    pathologicalSeries();
    chaoticBankSociety();
    siegfriedRump();
    return 0;
}
