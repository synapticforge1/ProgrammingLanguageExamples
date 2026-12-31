// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Transliterated from main_swift.swift (Rosetta Code has no Vala solution); Vala's GLib has no big integer, so a small 256-bit unsigned integer (eight 32-bit limbs; 7^73 needs 205 bits) stands in. Task text: GFDL 1.3. See ATTRIBUTION.md.
const int LIMBS = 8;

// little-endian 32-bit limbs
uint32[] big_from (uint32 v) {
    var r = new uint32[LIMBS];
    r[0] = v;
    return r;
}

int big_cmp (uint32[] a, uint32[] b) {
    for (int i = LIMBS - 1; i >= 0; i--) {
        if (a[i] != b[i]) {
            return a[i] < b[i] ? -1 : 1;
        }
    }
    return 0;
}

uint32[] big_add (uint32[] a, uint32[] b) {
    var r = new uint32[LIMBS];
    uint64 carry = 0;
    for (int i = 0; i < LIMBS; i++) {
        uint64 s = (uint64) a[i] + (uint64) b[i] + carry;
        r[i] = (uint32) (s & 0xFFFFFFFF);
        carry = s >> 32;
    }
    return r;
}

// a - b, for a >= b
uint32[] big_sub (uint32[] a, uint32[] b) {
    var r = new uint32[LIMBS];
    int64 borrow = 0;
    for (int i = 0; i < LIMBS; i++) {
        int64 d = (int64) a[i] - (int64) b[i] - borrow;
        borrow = d < 0 ? 1 : 0;
        if (d < 0) {
            d += 4294967296;
        }
        r[i] = (uint32) d;
    }
    return r;
}

uint32[] big_shl2 (uint32[] a) {
    var r = new uint32[LIMBS];
    uint32 carry = 0;
    for (int i = 0; i < LIMBS; i++) {
        r[i] = (a[i] << 2) | carry;
        carry = a[i] >> 30;
    }
    return r;
}

uint32[] big_shr (uint32[] a, int k) {
    var r = new uint32[LIMBS];
    for (int i = 0; i < LIMBS; i++) {
        uint32 hi = i + 1 < LIMBS ? a[i + 1] : 0;
        r[i] = (a[i] >> k) | (hi << (32 - k));
    }
    return r;
}

uint32[] big_times (uint32[] a, uint32 m) {
    var r = new uint32[LIMBS];
    uint64 carry = 0;
    for (int i = 0; i < LIMBS; i++) {
        uint64 p = (uint64) a[i] * (uint64) m + carry;
        r[i] = (uint32) (p & 0xFFFFFFFF);
        carry = p >> 32;
    }
    return r;
}

// divides a in place and returns the remainder
uint32 big_divmod (uint32[] a, uint32 d) {
    uint64 rem = 0;
    for (int i = LIMBS - 1; i >= 0; i--) {
        uint64 cur = (rem << 32) | (uint64) a[i];
        a[i] = (uint32) (cur / d);
        rem = cur % d;
    }
    return (uint32) rem;
}

uint32[] isqrt (uint32[] num) {
    var x = num;
    var one = big_from (1);
    var q = big_from (1);
    while (big_cmp (q, x) <= 0) {
        q = big_shl2 (q);
    }
    var r = big_from (0);
    while (big_cmp (q, one) > 0) {
        q = big_shr (q, 2);
        var s = big_add (r, q);            // t = x - r - q
        bool ok = big_cmp (x, s) >= 0;     // t >= 0
        r = big_shr (r, 1);
        if (ok) {
            x = big_sub (x, s);
            r = big_add (r, q);
        }
    }
    return r;
}

string commatize (uint32[] num, int width) {
    var n = num;
    var digits = new StringBuilder ();
    var zero = big_from (0);
    do {
        uint32 d = big_divmod (n, 10);
        digits.prepend_c ((char) (48 + d));
    } while (big_cmp (n, zero) != 0);
    string s = digits.str;
    var o = new StringBuilder ();
    for (int i = 0; i < s.length; i++) {
        if (i > 0 && (s.length - i) % 3 == 0) {
            o.append_c (',');
        }
        o.append_c (s[i]);
    }
    string body = o.str;
    var res = new StringBuilder ();
    for (int i = body.length; i < width; i++) {
        res.append_c (' ');
    }
    res.append (body);
    return res.str;
}

void main () {
    print ("The integer square root of integers from 0 to 65 are:\n");
    var line = new StringBuilder ();
    for (int n = 0; n <= 65; n++) {
        line.append ("%u ".printf (isqrt (big_from ((uint32) n))[0]));
    }
    print ("%s\n", line.str);

    print ("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:\n");
    print ("power                                    7 ^ power                                                 integer square root\n");
    print ("----- --------------------------------------------------------------------------------- -----------------------------------------\n");
    var p = big_from (7);
    for (int n = 1; n <= 73; n += 2) {
        print ("%2d %s   %s\n", n, commatize (p, 84), commatize (isqrt (p), 41));
        p = big_times (p, 49);
    }
}
