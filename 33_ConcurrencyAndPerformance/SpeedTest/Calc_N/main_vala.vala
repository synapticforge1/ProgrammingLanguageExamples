// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_rs.rs.
// Note: `valac` builds without optimization unless told to; build a speed test with `-X -O2`.
int64 partial (int64 n, int64 a1) {
    int64 acc = 0;
    int64 r1 = n - a1;
    for (int64 a2 = a1; a2 <= r1 / 7; a2++) {
        int64 r2 = r1 - a2;
        int64 x2 = a1 ^ a2;
        for (int64 a3 = a2; a3 <= r2 / 6; a3++) {
            int64 r3 = r2 - a3;
            int64 x3 = x2 ^ a3;
            for (int64 a4 = a3; a4 <= r3 / 5; a4++) {
                int64 r4 = r3 - a4;
                int64 x4 = x3 ^ a4;
                for (int64 a5 = a4; a5 <= r4 / 4; a5++) {
                    int64 r5 = r4 - a5;
                    int64 x5 = x4 ^ a5;
                    for (int64 a6 = a5; a6 <= r5 / 3; a6++) {
                        int64 r6 = r5 - a6;
                        int64 x6 = x5 ^ a6;
                        for (int64 a7 = a6; a7 <= r6 / 2; a7++) {
                            int64 a8 = r6 - a7;
                            acc += x6 ^ a7 ^ a8;
                        }
                    }
                }
            }
        }
    }
    return acc;
}

// One thread per CPU core; thread k takes a1 = 1 + k, 1 + k + cores, ...
int64 worker (int64 n, int64 first, int64 step) {
    int64 sum = 0;
    for (int64 a1 = first; a1 <= n / 8; a1 += step) {
        sum += partial (n, a1);
    }
    return sum;
}

void calc_n (int64 n) {
    int64 t1 = get_monotonic_time ();
    int cores = (int) get_num_processors ();
    Thread<int64?>[] threads = {};
    for (int k = 0; k < cores; k++) {
        int64 first = 1 + k;
        int64 step = cores;
        threads += new Thread<int64?> ("w", () => { return worker (n, first, step); });
    }
    int64 total = 0;
    foreach (var t in threads) {
        total += t.join ();
    }
    print ("n = %lld, ans = %lld\n", n, total);
    stderr.printf ("n = %lld, cost = %.6fs\n", n, (get_monotonic_time () - t1) / 1e6);
}

void main () {
    int64[] values = { 100, 160, 300, 400, 500, 600 };
    foreach (int64 n in values) {
        calc_n (n);
    }
}
