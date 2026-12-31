// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Transliterated from main_py.py (Rosetta Code has no Vala solution); sqrt is loaded from libm.so.6 by dlopen because valac does not link libm by itself. Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);

[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn (double x);

LibmFn c_sqrt;

int isqrt (int n) {
    int r = (int) c_sqrt ((double) n);
    while (r * r > n) r--;
    while ((r + 1) * (r + 1) <= n) r++;
    return r;
}

// Fills out (3 ints per triple) with the sorted triples (a <= b <= c) of sides 1..n with
// a*a + b*b + coeff*a*b == c*c, lowest first, and returns how many.
int triples (int n, int coeff, int[] out) {
    int count = 0;
    for (int a = 1; a <= n; a++) {
        for (int b = 1; b <= a; b++) {
            int c2 = a * a + b * b + coeff * a * b;
            int c = isqrt (c2);
            if (c <= n && c * c == c2) {
                int[] t = { a, b, c };
                for (int i = 0; i < 3; i++) {
                    for (int j = i + 1; j < 3; j++) {
                        if (t[j] < t[i]) {
                            int s = t[i];
                            t[i] = t[j];
                            t[j] = s;
                        }
                    }
                }
                out[3 * count] = t[0];
                out[3 * count + 1] = t[1];
                out[3 * count + 2] = t[2];
                count++;
            }
        }
    }
    for (int i = 1; i < count; i++) {
        int k0 = out[3 * i];
        int k1 = out[3 * i + 1];
        int k2 = out[3 * i + 2];
        int j = i - 1;
        while (j >= 0 && (out[3 * j] > k0 || (out[3 * j] == k0 && (out[3 * j + 1] > k1 || (out[3 * j + 1] == k1 && out[3 * j + 2] > k2))))) {
            out[3 * j + 3] = out[3 * j];
            out[3 * j + 4] = out[3 * j + 1];
            out[3 * j + 5] = out[3 * j + 2];
            j--;
        }
        out[3 * j + 3] = k0;
        out[3 * j + 4] = k1;
        out[3 * j + 5] = k2;
    }
    return count;
}

// The 60 degree triples for sides 1..n whose sides are not all equal, counted without keeping them.
int count_not_all_equal (int n) {
    int count = 0;
    for (int a = 1; a <= n; a++) {
        for (int b = 1; b <= a; b++) {
            int c2 = a * a + b * b - a * b;
            int c = isqrt (c2);
            if (c <= n && c * c == c2 && !(a == b && b == c)) {
                count++;
            }
        }
    }
    return count;
}

void main () {
    void* m = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    c_sqrt = (LibmFn) dlsym (m, "sqrt");
    print ("Integer triangular triples for sides 1..13:\n");
    int[] angles = { 90, 60, 120 };
    int[] coeffs = { 0, -1, 1 };
    int[] found = new int[3 * 64];
    for (int k = 0; k < 3; k++) {
        int count = triples (13, coeffs[k], found);
        var sb = new StringBuilder ();
        for (int i = 0; i < count; i++) {
            if (i > 0) sb.append (", ");
            sb.append ("(%d, %d, %d)".printf (found[3 * i], found[3 * i + 1], found[3 * i + 2]));
        }
        print ("  %3d degrees has %d solutions:\n    [%s]\n", angles[k], count, sb.str);
    }
    print ("Extra credit: %d\n", count_not_all_equal (10000));
}
