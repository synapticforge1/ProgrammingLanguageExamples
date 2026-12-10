// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_py.py.
// Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or GLib's qsort_with_data (C qsort) otherwise.

void builtin_sort (int[] a) {
    GLib.qsort_with_data<int> (a, sizeof (int), (x, y) => {
        return (x > y) ? 1 : ((x < y) ? -1 : 0);
    });
}

void radix_sort (int[] a, int mx) {
    int n = a.length;
    int[] tmp = new int[n];
    bool in_a = true;
    int shift = 0;
    while (shift < 32 && (mx >> shift) > 0) {
        int[] cnt = new int[257];
        if (in_a) {
            for (int i = 0; i < n; i++) cnt[((a[i] >> shift) & 255) + 1]++;
            for (int i = 0; i < 256; i++) cnt[i + 1] += cnt[i];
            for (int i = 0; i < n; i++) {
                int k = (a[i] >> shift) & 255;
                tmp[cnt[k]++] = a[i];
            }
        } else {
            for (int i = 0; i < n; i++) cnt[((tmp[i] >> shift) & 255) + 1]++;
            for (int i = 0; i < 256; i++) cnt[i + 1] += cnt[i];
            for (int i = 0; i < n; i++) {
                int k = (tmp[i] >> shift) & 255;
                a[cnt[k]++] = tmp[i];
            }
        }
        in_a = !in_a;
        shift += 8;
    }
    if (!in_a) {
        for (int i = 0; i < n; i++) a[i] = tmp[i];
    }
}

void engine_sort (int[] a) {
    int n = a.length;
    bool is_sorted = true;
    bool is_rev = true;
    int mn = a[0];
    int mx = a[0];
    for (int i = 1; i < n; i++) {
        if (a[i] < a[i - 1]) is_sorted = false;
        if (a[i] > a[i - 1]) is_rev = false;
        if (a[i] < mn) mn = a[i];
        if (a[i] > mx) mx = a[i];
    }
    if (is_sorted) return;
    if (is_rev) {
        for (int i = 0, j = n - 1; i < j; i++, j--) {
            int t = a[i]; a[i] = a[j]; a[j] = t;
        }
        return;
    }
    if ((int64) mx - mn < (int64) n * 5 && mn >= 0) radix_sort (a, mx);
    else builtin_sort (a);
}

void hybrid_sort (int[] a) {
    int n = a.length;
    if (n < 10000) { builtin_sort (a); return; }
    int f = a[0];
    int m = a[n / 2];
    int l = a[n - 1];
    bool structured = (f <= m && m <= l) || (f >= m && m >= l);
    if (structured) builtin_sort (a);
    else engine_sort (a);
}

// Park-Miller "minstd": state starts at 1 for each size.
uint64 seed = 0;
uint32 minstd () {
    seed = seed * 48271 % 2147483647;
    return (uint32) seed;
}

int[] make_data (int scene, int size) {
    int[] d = new int[size];
    seed = 1;
    for (int i = 0; i < size; i++) {
        if (scene == 0) d[i] = 1;
        else if (scene == 1) d[i] = i;
        else if (scene == 2) d[i] = (int) (minstd () % (uint32) (size + 1));
        else d[i] = size - i;
    }
    return d;
}

string pad (string s, int w) {
    var sb = new StringBuilder (s);
    while (sb.len < w) sb.append_c (' ');
    return sb.str;
}

int main () {
    int[] sizes = { 1000, 10000, 100000, 1000000 };
    string[] scenes = { "ones", "ascending", "random", "descending" };
    string[] names = { "qsort_builtin", "RADIX_ENGINE", "VALA_HYBRID" };
    var head = new StringBuilder (pad ("Algorithm", 20));
    foreach (int s in sizes) head.append (" " + pad (s.to_string (), 10));
    stderr.printf ("%s\n", head.str);
    for (int sc = 0; sc < 4; sc++) {
        stderr.printf ("\n--- Data: %s ---\n", scenes[sc]);
        int[,] first = new int[4, 1000000];  // the first algorithm's result for each size
        bool[] agree = { true, true, true, true };  // every result so far sorted and equal to the first
        for (int al = 0; al < 3; al++) {
            var row = new StringBuilder (pad (names[al], 20));
            for (int si = 0; si < 4; si++) {
                int n = sizes[si];
                int[] d = make_data (sc, n);
                int64 sum = 0;
                for (int i = 0; i < n; i++) sum += d[i];
                var timer = new Timer ();
                timer.start ();
                if (al == 0) builtin_sort (d);
                else if (al == 1) engine_sort (d);
                else hybrid_sort (d);
                timer.stop ();
                double el = timer.elapsed ();
                int64 sum2 = 0;
                for (int i = 0; i < n; i++) {
                    sum2 += d[i];
                    if (i > 0 && d[i] < d[i - 1]) agree[si] = false;
                }
                if (sum != sum2) agree[si] = false;
                if (al == 0) {
                    for (int i = 0; i < n; i++) first[si, i] = d[i];
                } else {
                    for (int i = 0; i < n; i++) if (first[si, i] != d[i]) { agree[si] = false; break; }
                }
                row.append (pad ("%.4f".printf (el), 11));
            }
            stderr.printf ("%s\n", row.str);
        }
        for (int si = 0; si < 4; si++) {
            int n = sizes[si];
            if (!agree[si]) { print ("MISMATCH in %s %d\n", scenes[sc], n); return 1; }
            int64 sum = 0;
            for (int i = 0; i < n; i++) sum += first[si, i];
            print ("%s %7d: sorted, sum %s, min %d, max %d\n", pad (scenes[sc], 10), n, sum.to_string (), first[si, 0], first[si, n - 1]);
        }
    }
    print ("All sorts agree.\n");
    return 0;
}
