// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_py.py.
// Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or std::sort (introsort) otherwise.
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <vector>

using Vec = std::vector<int>;

static void builtin_sort(Vec &a) { std::sort(a.begin(), a.end()); }

static void radix_sort(Vec &a, int mx) {
    size_t n = a.size();
    Vec tmp(n);
    Vec *src = &a, *dst = &tmp;
    for (int shift = 0; shift < 32 && (mx >> shift) > 0; shift += 8) {
        size_t cnt[257] = {0};
        for (size_t i = 0; i < n; i++) cnt[(((*src)[i] >> shift) & 255) + 1]++;
        for (int i = 0; i < 256; i++) cnt[i + 1] += cnt[i];
        for (size_t i = 0; i < n; i++) (*dst)[cnt[((*src)[i] >> shift) & 255]++] = (*src)[i];
        std::swap(src, dst);
    }
    if (src != &a) a = *src;
}

static void engine_sort(Vec &a) {
    size_t n = a.size();
    bool is_sorted = true, is_rev = true;
    int mn = a[0], mx = a[0];
    for (size_t i = 1; i < n; i++) {
        if (a[i] < a[i - 1]) is_sorted = false;
        if (a[i] > a[i - 1]) is_rev = false;
        mn = std::min(mn, a[i]);
        mx = std::max(mx, a[i]);
    }
    if (is_sorted) return;
    if (is_rev) { std::reverse(a.begin(), a.end()); return; }
    if ((long long)mx - mn < (long long)n * 5 && mn >= 0) radix_sort(a, mx);
    else builtin_sort(a);
}

static void hybrid_sort(Vec &a) {
    size_t n = a.size();
    if (n < 10000) { builtin_sort(a); return; }
    int f = a[0], m = a[n / 2], l = a[n - 1];
    bool structured = (f <= m && m <= l) || (f >= m && m >= l);
    if (structured) builtin_sort(a);
    else engine_sort(a);
}

// Park-Miller "minstd": state starts at 1 for each size.
static uint64_t seed;
static uint32_t minstd() {
    seed = seed * 48271ULL % 2147483647ULL;
    return (uint32_t)seed;
}

static Vec make_data(int scene, int size) {
    Vec d(size);
    seed = 1;
    for (int i = 0; i < size; i++) {
        if (scene == 0) d[i] = 1;
        else if (scene == 1) d[i] = i;
        else if (scene == 2) d[i] = (int)(minstd() % (uint32_t)(size + 1));
        else d[i] = size - i;
    }
    return d;
}

int main() {
    const int sizes[] = {1000, 10000, 100000, 1000000};
    const char *scenes[] = {"ones", "ascending", "random", "descending"};
    const char *names[] = {"std_sort_builtin", "RADIX_ENGINE", "CPP_HYBRID"};
    std::fprintf(stderr, "%-20s", "Algorithm");
    for (int s : sizes) std::fprintf(stderr, " %-10d", s);
    std::fprintf(stderr, "\n");
    for (int sc = 0; sc < 4; sc++) {
        std::fprintf(stderr, "\n--- Data: %s ---\n", scenes[sc]);
        Vec first[4];                   // the first algorithm's result for each size
        bool agree[4] = {true, true, true, true};  // every result so far sorted and equal to the first
        for (int al = 0; al < 3; al++) {
            std::fprintf(stderr, "%-20s", names[al]);
            for (int s = 0; s < 4; s++) {
                int n = sizes[s];
                Vec d = make_data(sc, n);
                long long sum = 0;
                for (int v : d) sum += v;
                auto t0 = std::chrono::steady_clock::now();
                if (al == 0) builtin_sort(d);
                else if (al == 1) engine_sort(d);
                else hybrid_sort(d);
                auto t1 = std::chrono::steady_clock::now();
                long long sum2 = 0;
                for (int i = 0; i < n; i++) { sum2 += d[i]; if (i > 0 && d[i] < d[i - 1]) agree[s] = false; }
                if (sum != sum2) agree[s] = false;
                if (al == 0) first[s] = d;
                else if (d != first[s]) agree[s] = false;
                std::fprintf(stderr, "%-11.4f", std::chrono::duration<double>(t1 - t0).count());
            }
            std::fprintf(stderr, "\n");
        }
        for (int s = 0; s < 4; s++) {
            int n = sizes[s];
            if (!agree[s]) { std::printf("MISMATCH in %s %d\n", scenes[sc], n); return 1; }
            long long sum = 0;
            for (int v : first[s]) sum += v;
            std::printf("%-10s %7d: sorted, sum %lld, min %d, max %d\n", scenes[sc], n, sum, first[s][0], first[s][n - 1]);
        }
    }
    std::printf("All sorts agree.\n");
    return 0;
}
