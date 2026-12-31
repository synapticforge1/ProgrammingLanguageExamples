// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).

const int CAP = 1200;
const string E = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351";

// unsigned big integer: decimal digits, least significant first, no leading zeros (len 0 is zero)
class Big {
    public int len = 0;
    public int[] d = new int[CAP];

    public Big copy() {
        var c = new Big();
        c.len = len;
        for (int i = 0; i < len; i++) c.d[i] = d[i];
        return c;
    }

    public static Big of(long v0) {
        var a = new Big();
        long v = v0;
        while (v > 0) {
            a.d[a.len++] = (int) (v % 10);
            v /= 10;
        }
        return a;
    }

    public static Big from_str(string s) {
        var a = new Big();
        int n = s.length;
        a.len = n;
        for (int i = 0; i < n; i++) a.d[i] = (int) s[n - 1 - i] - 48;
        a.trim();
        return a;
    }

    public static Big pow10(int s) {
        var a = new Big();
        a.len = s + 1;
        a.d[s] = 1;
        return a;
    }

    public void trim() {
        while (len > 0 && d[len - 1] == 0) len--;
    }

    public void mul_small(long k) {
        long carry = 0;
        for (int i = 0; i < len; i++) {
            long v = d[i] * k + carry;
            d[i] = (int) (v % 10);
            carry = v / 10;
        }
        while (carry > 0) {
            d[len++] = (int) (carry % 10);
            carry /= 10;
        }
    }

    public int cmp(Big b) {
        if (len != b.len) return len < b.len ? -1 : 1;
        for (int i = len - 1; i >= 0; i--)
            if (d[i] != b.d[i]) return d[i] < b.d[i] ? -1 : 1;
        return 0;
    }

    public void add(Big b) {
        int n = len > b.len ? len : b.len;
        int carry = 0;
        for (int i = 0; i < n; i++) {
            int v = (i < len ? d[i] : 0) + (i < b.len ? b.d[i] : 0) + carry;
            d[i] = v % 10;
            carry = v / 10;
        }
        len = n;
        if (carry > 0) d[len++] = carry;
    }

    // this -= b, requires this >= b
    public void sub(Big b) {
        int borrow = 0;
        for (int i = 0; i < len; i++) {
            int v = d[i] - (i < b.len ? b.d[i] : 0) - borrow;
            borrow = v < 0 ? 1 : 0;
            d[i] = v < 0 ? v + 10 : v;
        }
        trim();
    }

    // drops the k lowest digits
    public void shr(int k) {
        if (k >= len) {
            len = 0;
            return;
        }
        for (int i = 0; i < len - k; i++) d[i] = d[i + k];
        for (int i = len - k; i < len; i++) d[i] = 0;
        len -= k;
    }
}

// num / den with 16 decimals, half up (num, den > 0)
string div16(Big num, Big den) {
    Big r = num.copy();
    int q0 = 0;
    while (r.cmp(den) >= 0) {
        r.sub(den);
        q0++;
    }
    int[] f = new int[17];
    for (int i = 0; i < 17; i++) {
        r.mul_small(10);
        int dg = 0;
        while (r.cmp(den) >= 0) {
            r.sub(den);
            dg++;
        }
        f[i] = dg;
    }
    if (f[16] >= 5) {
        int i = 15;
        while (i >= 0 && f[i] == 9) {
            f[i] = 0;
            i--;
        }
        if (i >= 0) f[i]++;
        else q0++;
    }
    var sb = new StringBuilder();
    sb.append("%d.".printf(q0));
    for (int i = 0; i < 16; i++) sb.append("%d".printf(f[i]));
    return sb.str;
}

void pathological_series() {
    // v(n) = M(n) / M(n-1) with M(k+1) = 111 M(k) - 1130 M(k-1) + 3000 M(k-2): the same sequence, in exact integers
    // (M(k) = -N(k) for k >= 2, where N(0) = 1, N(1) = 2, N(2) = -8; M(2), M(3), M(4) = 8, 148, 1388)
    var m = new Big[101];
    m[2] = Big.of(8);
    m[3] = Big.of(148);
    m[4] = Big.of(1388);
    for (int k = 4; k < 100; k++) {
        Big t = m[k - 2].copy();
        t.mul_small(3000);
        Big next = m[k].copy();
        next.mul_small(111);
        next.add(t);
        t = m[k - 1].copy();
        t.mul_small(1130);
        next.sub(t);
        m[k + 1] = next;
    }
    int[] shown = { 3, 4, 5, 6, 7, 8, 20, 30, 50, 100 };
    foreach (int n in shown) {
        print("%4d -> %s\n", n, div16(m[n], m[n - 1]));
    }
    print("\n");
}

// value = m / 10^s, rounded to 500 significant digits, half to even
void round500(Big m, ref int s) {
    if (m.len <= 500) return;
    int k = m.len - 500;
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
    if (c > 0 || (c == 0 && (m.d[0] & 1) == 1)) {
        m.add(Big.of(1));
        if (m.len > 500) {
            m.shr(1);
            s -= 1;
        }
    }
}

// the balance after the given years as 16-decimal text
string balance(int years) {
    var digits = new StringBuilder();
    for (int i = 0; i < E.length; i++)
        if (E[i] != '.') digits.append_c(E[i]);
    int s = digits.str.length - 1;
    bool neg = false;
    Big m = Big.from_str(digits.str);
    m.sub(Big.pow10(s));
    round500(m, ref s);
    for (int year = 1; year <= years; year++) {
        m.mul_small(year);
        round500(m, ref s);
        Big p = Big.pow10(s);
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
        round500(m, ref s);
    }
    // 16 decimals, half up: digits above s - 16, plus one when digit s - 17 is 5 or more
    bool round_up = (s - 17 < m.len && m.d[s - 17] >= 5);
    m.shr(s - 16);
    if (round_up) m.add(Big.of(1));
    var sb = new StringBuilder();
    if (neg && m.len > 0) sb.append_c('-');
    int total = m.len > 17 ? m.len : 17;
    for (int i = total - 1; i >= 0; i--) {
        sb.append_c((char) ('0' + (i < m.len ? m.d[i] : 0)));
        if (i == 16) sb.append_c('.');
    }
    return sb.str;
}

void chaotic_bank_society() {
    print("Bank balance after 25 years =  %s\n\n", balance(25));
    for (int year = 200; year <= 255; year += 5) {
        print("%d -> %s\n", year, balance(year));
    }
    print("\n");
}

void siegfried_rump() {
    // 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4: 333.75 b^6 = 1335 (b/4) b^5, 5.5 b^8 = 11 (b/2) b^7
    // pos = 333.75 b^6 + 11 a^4 b^2 + 5.5 b^8, neg = a^2 (b^6 + 121 b^4 + 2); pos - neg = -2 here
    long a = 77617;
    long b = 33096;
    Big pos = Big.of(1335 * (b / 4));
    for (int i = 0; i < 5; i++) pos.mul_small(b);
    Big t = Big.of(11 * (b / 2));
    for (int i = 0; i < 7; i++) t.mul_small(b);
    pos.add(t);
    t = Big.of(11);
    for (int i = 0; i < 4; i++) t.mul_small(a);
    for (int i = 0; i < 2; i++) t.mul_small(b);
    pos.add(t);
    Big neg = Big.of(1);  // b^6
    for (int i = 0; i < 6; i++) neg.mul_small(b);
    t = Big.of(121);
    for (int i = 0; i < 4; i++) t.mul_small(b);
    neg.add(t);
    neg.add(Big.of(2));
    neg.mul_small(a);
    neg.mul_small(a);
    // r = neg - pos, so the integer clauses sum to -r and f = -r + a / (2b) = (a - r 2b) / (2b)
    neg.sub(pos);
    neg.mul_small(2 * b);
    Big av = Big.of(a);
    Big den = Big.of(2 * b);
    if (neg.cmp(av) >= 0) {
        neg.sub(av);
        print("rump(77617, 33096) =  -%s\n", div16(neg, den));
    } else {
        av.sub(neg);
        print("rump(77617, 33096) =  %s\n", div16(av, den));
    }
}

void main() {
    pathological_series();
    chaotic_bank_society();
    siegfried_rump();
}
