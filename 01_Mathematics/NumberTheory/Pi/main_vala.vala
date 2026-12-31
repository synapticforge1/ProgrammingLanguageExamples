// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala's GLib has no big integer, so Big is a small digit-array integer: little-endian limbs in base 10^14, all of them
// 0..10^14-1 except the top one, which carries the sign (r is negative at times). k, l and n stay small and are int64.

const int64 BASE = 100000000000000;

class Big {
    public int64[] d;   // no zero limb at the top; empty is zero

    public Big (int64 v) {
        d = {};
        if (v != 0) {
            d += v;
        }
    }

    // a * ma + b * mb + c
    public Big.linear (Big a, int64 ma, Big b, int64 mb, int64 c = 0) {
        int len = int.max (a.d.length, b.d.length);
        d = new int64[len + 1];
        int64 carry = c;
        for (int i = 0; i < len; i++) {
            int64 v = carry;
            if (i < a.d.length) {
                v += a.d[i] * ma;
            }
            if (i < b.d.length) {
                v += b.d[i] * mb;
            }
            carry = v / BASE;
            v %= BASE;
            if (v < 0) {   // round down, not toward zero
                v += BASE;
                carry--;
            }
            d[i] = v;
        }
        d[len++] = carry;
        // drop zero limbs at the top, and fold a top limb of -1 into the one below
        while (len > 0 && (d[len - 1] == 0 || (d[len - 1] == -1 && len > 1))) {
            if (d[len - 1] == -1) {
                d[len - 2] -= BASE;
            }
            len--;
        }
        d.resize (len);
    }

    public bool is_negative () {
        return d.length > 0 && d[d.length - 1] < 0;
    }

    // the three top limbs as a double
    double top () {
        double x = 0;
        for (int j = 1; j <= 3; j++) {
            x = x * BASE + (d.length >= j ? d[d.length - j] : 0);
        }
        return x;
    }

    // this / b rounded down, for a small quotient: estimated from the top limbs, then corrected with the exact remainder
    public int64 floor_div (Big b) {
        double ratio = top () / b.top () * Math.pow (BASE, d.length - b.d.length);
        var quotient = (int64) ratio;
        var rem = new Big.linear (this, 1, b, -quotient);
        while (rem.is_negative ()) {
            quotient--;
            rem = new Big.linear (rem, 1, b, 1);
        }
        while (true) {
            var next = new Big.linear (rem, 1, b, -1);
            if (next.is_negative ()) {
                return quotient;
            }
            quotient++;
            rem = next;
        }
    }
}

class PiGenerator {
    Big q = new Big (1);
    Big r = new Big (0);
    Big t = new Big (1);
    int64 k = 1;
    int64 n = 3;
    int64 l = 3;

    public int64 next () {
        while (true) {
            // 4 * q + r - t < n * t
            var upper = new Big.linear (q, 4, r, 1);
            if (new Big.linear (upper, 1, t, -(n + 1)).is_negative ()) {
                int64 result = n;
                n = new Big.linear (q, 30, r, 10).floor_div (t) - 10 * n;
                q = new Big.linear (q, 10, q, 0);
                r = new Big.linear (r, 10, t, -10 * result);
                return result;
            } else {
                var nr = new Big.linear (q, 2 * l, r, l);
                var numerator = new Big.linear (q, 7 * k, r, l, 2);
                q = new Big.linear (q, k, q, 0);
                t = new Big.linear (t, l, t, 0);
                n = numerator.floor_div (t);
                l += 2;
                k += 1;
                r = nr;
            }
        }
    }
}

void main () {
    var pi_generator = new PiGenerator ();
    for (int count = 1; count <= 1000; count++) {
        print ("%s", pi_generator.next ().to_string ());
        if (count % 40 == 0) {
            print ("\n");
        }
    }
}
