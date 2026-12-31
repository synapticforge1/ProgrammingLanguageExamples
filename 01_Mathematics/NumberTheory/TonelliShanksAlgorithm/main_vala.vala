// Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// GLib has no big integer, so this file holds the minimal arithmetic the task needs: a 192-bit unsigned number
// (6 x 32-bit limbs) with add, subtract, compare, multiply and divide by a small number, and modular multiplication
// by double-and-add (p is 167 bits, so every sum stays below 2^168).
const int LIMBS = 6;

uint32[] big_from (uint32 v) {
    var r = new uint32[LIMBS]; // little-endian limbs
    r[0] = v;
    return r;
}

// x = x * m + a
void mul_small_add (uint32[] x, uint32 m, uint32 a) {
    uint64 carry = a;
    for (int i = 0; i < LIMBS; i++) {
        uint64 t = (uint64) x[i] * m + carry;
        x[i] = (uint32) (t & 0xffffffff);
        carry = t >> 32;
    }
}

// x = x / m, returns the remainder
uint32 divmod_small (uint32[] x, uint32 m) {
    uint64 rem = 0;
    for (int i = LIMBS - 1; i >= 0; i--) {
        uint64 t = (rem << 32) | x[i];
        x[i] = (uint32) (t / m);
        rem = t % m;
    }
    return (uint32) rem;
}

bool is_zero (uint32[] x) {
    for (int i = 0; i < LIMBS; i++) {
        if (x[i] != 0) return false;
    }
    return true;
}

int cmp (uint32[] a, uint32[] b) {
    for (int i = LIMBS - 1; i >= 0; i--) {
        if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
    }
    return 0;
}

uint32[] add (uint32[] a, uint32[] b) {
    var r = new uint32[LIMBS];
    uint64 carry = 0;
    for (int i = 0; i < LIMBS; i++) {
        uint64 t = (uint64) a[i] + b[i] + carry;
        r[i] = (uint32) (t & 0xffffffff);
        carry = t >> 32;
    }
    return r;
}

uint32[] sub (uint32[] a, uint32[] b) { // a >= b
    var r = new uint32[LIMBS];
    int64 borrow = 0;
    for (int i = 0; i < LIMBS; i++) {
        int64 t = (int64) a[i] - (int64) b[i] - borrow;
        borrow = t < 0 ? 1 : 0;
        r[i] = (uint32) (t & 0xffffffff);
    }
    return r;
}

uint32[] addmod (uint32[] a, uint32[] b, uint32[] n) { // a, b < n
    uint32[] s = add (a, b);
    if (cmp (s, n) >= 0) s = sub (s, n);
    return s;
}

uint32[] mulmod (uint32[] a, uint32[] b, uint32[] n) {
    uint32[] r = big_from (0);
    for (int i = LIMBS * 32 - 1; i >= 0; i--) {
        r = addmod (r, r, n);
        if (((b[i / 32] >> (i % 32)) & 1) == 1) r = addmod (r, a, n);
    }
    return r;
}

uint32[] modpow (uint32[] a, uint32[] b, uint32[] n) {
    uint32[] x = big_from (1);
    uint32[] y = a[0:LIMBS];
    uint32[] e = b[0:LIMBS];
    while (!is_zero (e)) {
        if ((e[0] & 1) == 1) x = mulmod (x, y, n);
        y = mulmod (y, y, n);
        divmod_small (e, 2);
    }
    return x;
}

class Solution {
    public uint32[] root1;
    public uint32[] root2;
    public bool exists;

    public Solution (uint32[] root1, uint32[] root2, bool exists) {
        this.root1 = root1;
        this.root2 = root2;
        this.exists = exists;
    }
}

Solution ts (uint32[] n, uint32[] p) {
    uint32[] one = big_from (1);
    uint32[] pm1 = sub (p, one);
    uint32[] half = pm1[0:LIMBS]; // (p - 1) / 2
    divmod_small (half, 2);

    if (cmp (modpow (n, half, p), one) != 0) {
        return new Solution (big_from (0), big_from (0), false);
    }

    uint32[] q = pm1[0:LIMBS];
    uint64 ss = 0;
    while ((q[0] & 1) == 0) {
        ss += 1;
        divmod_small (q, 2);
    }

    if (ss == 1) {
        uint32[] e = add (p, one); // (p + 1) / 4
        divmod_small (e, 4);
        uint32[] r1 = modpow (n, e, p);
        return new Solution (r1, sub (p, r1), true);
    }

    uint32[] z = big_from (2);
    while (cmp (modpow (z, half, p), pm1) != 0) {
        z = add (z, one);
    }

    uint32[] c = modpow (z, q, p);
    uint32[] e = add (q, one); // (q + 1) / 2
    divmod_small (e, 2);
    uint32[] r = modpow (n, e, p);
    uint32[] t = modpow (n, q, p);
    uint64 m = ss;

    while (cmp (t, one) != 0) {
        uint64 i = 0;
        uint32[] zz = t[0:LIMBS];
        while (cmp (zz, one) != 0 && i < m - 1) {
            zz = mulmod (zz, zz, p);
            i++;
        }
        uint32[] b = c[0:LIMBS];
        for (uint64 k = m - i - 1; k > 0; k--) {
            b = mulmod (b, b, p);
        }
        r = mulmod (r, b, p);
        c = mulmod (b, b, p);
        t = mulmod (t, c, p);
        m = i;
    }
    return new Solution (r, sub (p, r), true);
}

uint32[] parse_dec (string s) {
    uint32[] r = big_from (0);
    for (int i = 0; i < s.length; i++) mul_small_add (r, 10, (uint32) (s[i] - '0'));
    return r;
}

string to_dec (uint32[] v) {
    uint32[] x = v[0:LIMBS];
    var sb = new StringBuilder ();
    do {
        sb.prepend_c ((char) ('0' + divmod_small (x, 10)));
    } while (!is_zero (x));
    return sb.str;
}

void test (string ns, string ps) {
    var sol = ts (parse_dec (ns), parse_dec (ps));
    print ("n = %s p = %s\n", ns, ps);
    if (sol.exists) {
        print ("\t  roots : %s %s\n", to_dec (sol.root1), to_dec (sol.root2));
    } else {
        print ("\t  no solution exists\n");
    }
}

void main () {
    test ("10", "13");
    test ("56", "101");
    test ("1030", "10009");
    test ("44402", "100049");
    test ("665820697", "1000000009");
    test ("881398088036", "1000000000039");
    test ("41660815127637347468140745042827704103445750172002", "100000000000000000000000000000000000000000000000577");
}
