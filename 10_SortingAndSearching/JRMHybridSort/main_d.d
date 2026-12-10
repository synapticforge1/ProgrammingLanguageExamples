// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_c.c.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or Phobos' std.algorithm sort (introsort) otherwise.
import std.stdio, std.algorithm, std.datetime.stopwatch, std.array;

void builtinSort(int[] a) {
    a.sort();
}

void radixSort(int[] a, int mx) {
    immutable n = a.length;
    auto tmp = new int[n];
    int[] src = a, dst = tmp;
    for (int shift = 0; shift < 32 && (mx >> shift) > 0; shift += 8) {
        size_t[257] cnt;
        for (size_t i = 0; i < n; i++) cnt[((src[i] >> shift) & 255) + 1]++;
        for (size_t i = 0; i < 256; i++) cnt[i + 1] += cnt[i];
        for (size_t i = 0; i < n; i++) {
            immutable k = (src[i] >> shift) & 255;
            dst[cnt[k]++] = src[i];
        }
        auto t = src; src = dst; dst = t;
    }
    if (src.ptr != a.ptr) a[] = src[];
}

void engineSort(int[] a) {
    immutable n = a.length;
    bool isSorted = true, isRev = true;
    int mn = a[0], mx = a[0];
    for (size_t i = 1; i < n; i++) {
        if (a[i] < a[i - 1]) isSorted = false;
        if (a[i] > a[i - 1]) isRev = false;
        if (a[i] < mn) mn = a[i];
        if (a[i] > mx) mx = a[i];
    }
    if (isSorted) return;
    if (isRev) {
        a.reverse();
        return;
    }
    if (cast(long) mx - mn < cast(long) n * 5 && mn >= 0) radixSort(a, mx);
    else builtinSort(a);
}

void hybridSort(int[] a) {
    immutable n = a.length;
    if (n < 10000) { builtinSort(a); return; }
    immutable f = a[0], m = a[n / 2], l = a[n - 1];
    immutable structured = (f <= m && m <= l) || (f >= m && m >= l);
    if (structured) builtinSort(a);
    else engineSort(a);
}

// Park-Miller "minstd": state starts at 1 for each size.
ulong seed;
uint minstd() {
    seed = seed * 48271 % 2147483647;
    return cast(uint) seed;
}

int[] makeData(int scene, int size) {
    auto d = new int[size];
    seed = 1;
    foreach (i; 0 .. size) {
        if (scene == 0) d[i] = 1;
        else if (scene == 1) d[i] = i;
        else if (scene == 2) d[i] = cast(int)(minstd() % cast(uint)(size + 1));
        else d[i] = size - i;
    }
    return d;
}

int main() {
    immutable sizes = [1000, 10000, 100000, 1000000];
    immutable scenes = ["ones", "ascending", "random", "descending"];
    immutable names = ["sort_builtin", "RADIX_ENGINE", "D_HYBRID"];
    stderr.writef("%-20s", "Algorithm");
    foreach (s; sizes) stderr.writef(" %-10d", s);
    stderr.writeln();
    foreach (sc; 0 .. 4) {
        stderr.writefln("\n--- Data: %s ---", scenes[sc]);
        int[][4] first;                          // the first algorithm's result for each size
        bool[4] agree = [true, true, true, true]; // every result so far sorted and equal to the first
        foreach (al; 0 .. 3) {
            stderr.writef("%-20s", names[al]);
            foreach (si, n; sizes) {
                auto d = makeData(sc, n);
                long sum = 0;
                foreach (v; d) sum += v;
                auto sw = StopWatch(AutoStart.yes);
                if (al == 0) builtinSort(d);
                else if (al == 1) engineSort(d);
                else hybridSort(d);
                sw.stop();
                long sum2 = 0;
                foreach (i, v; d) {
                    sum2 += v;
                    if (i > 0 && v < d[i - 1]) agree[si] = false;
                }
                if (sum != sum2) agree[si] = false;
                if (al == 0) first[si] = d;
                else if (d != first[si]) agree[si] = false;
                stderr.writef("%-11.4f", sw.peek.total!"nsecs" / 1e9);
            }
            stderr.writeln();
        }
        foreach (si, n; sizes) {
            if (!agree[si]) {
                writefln("MISMATCH in %s %d", scenes[sc], n);
                return 1;
            }
            long sum = 0;
            foreach (v; first[si]) sum += v;
            writefln("%-10s %7d: sorted, sum %d, min %d, max %d", scenes[sc], n, sum, first[si][0], first[si][n - 1]);
        }
    }
    writeln("All sorts agree.");
    return 0;
}
