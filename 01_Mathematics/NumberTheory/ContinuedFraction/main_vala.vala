// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The shared output has 50 decimals, so the fraction is held exactly as P/Q in a small big-number type (128 limbs of 9 decimal digits): backward loop P, Q = b*Q, a*Q + P (temp = b / (a + temp)), then the 50 digits by long division with repeated subtraction, rounded half to even.
const int N = 128;
const int64 BASE = 1000000000;

struct Frac {
    public int64 a;
    public int64 b;
}

delegate Frac CoefFn (int n);

int64[] from_int (int64 v) {
    var r = new int64[N];
    r[0] = v;
    return r;
}

int64[] mul_small (int64[] x, int64 k) {
    var r = new int64[N];
    int64 c = 0;
    for (int i = 0; i < N; i++) {
        int64 v = x[i] * k + c;
        r[i] = v % BASE;
        c = v / BASE;
    }
    return r;
}

int64[] add (int64[] x, int64[] y) {
    var r = new int64[N];
    int64 c = 0;
    for (int i = 0; i < N; i++) {
        int64 v = x[i] + y[i] + c;
        r[i] = v % BASE;
        c = v / BASE;
    }
    return r;
}

int cmp (int64[] x, int64[] y) {
    for (int i = N - 1; i >= 0; i--) {
        if (x[i] != y[i]) {
            return x[i] < y[i] ? -1 : 1;
        }
    }
    return 0;
}

void sub (int64[] x, int64[] y) {
    int64 borrow = 0;
    for (int i = 0; i < N; i++) {
        int64 v = x[i] - y[i] - borrow;
        if (v < 0) {
            v += BASE;
            borrow = 1;
        } else {
            borrow = 0;
        }
        x[i] = v;
    }
}

Frac sqrt2 (int n) {
    return Frac () { a = n > 0 ? 2 : 1, b = 1 };
}

Frac napier (int n) {
    return Frac () { a = n > 0 ? n : 2, b = n > 1 ? n - 1 : 1 };
}

Frac pi (int n) {
    return Frac () { a = n > 0 ? 6 : 3, b = (int64) (2 * n - 1) * (2 * n - 1) };
}

string calc (CoefFn f, int n) {
    var p = from_int (0);
    var q = from_int (1);
    for (int ni = n; ni >= 1; ni--) {
        Frac c = f (ni);
        var np = mul_small (q, c.b);
        q = add (mul_small (q, c.a), p);
        p = np;
    }
    var r = add (mul_small (q, f (0).a), p);
    var digits = new int[51];
    for (int k = 0; k < 51; k++) {
        if (k > 0) {
            r = mul_small (r, 10);
        }
        int dg = 0;
        while (cmp (r, q) >= 0) {
            sub (r, q);
            dg++;
        }
        digits[k] = dg;
    }
    int c = cmp (mul_small (r, 2), q);
    if (c > 0 || (c == 0 && digits[50] % 2 == 1)) {
        for (int k = 50; k >= 0; k--) {
            digits[k]++;
            if (digits[k] < 10) {
                break;
            }
            digits[k] = 0;
        }
    }
    var sb = new StringBuilder ();
    sb.append (digits[0].to_string ());
    sb.append (".");
    for (int k = 1; k < 51; k++) {
        sb.append (digits[k].to_string ());
    }
    return sb.str;
}

void main () {
    print ("sqrt(2) ~ %s\n", calc (sqrt2, 200));
    print ("e       ~ %s\n", calc (napier, 200));
    print ("pi      ~ %s\n", calc (pi, 200));
}
