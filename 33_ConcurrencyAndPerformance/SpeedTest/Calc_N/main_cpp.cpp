// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_rs.rs.
#include <atomic>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <thread>
#include <vector>

using i64 = std::int64_t;

static i64 partial(i64 n, i64 a1) {
    i64 acc = 0, r1 = n - a1;
    for (i64 a2 = a1; a2 <= r1 / 7; a2++) {
        i64 r2 = r1 - a2, x2 = a1 ^ a2;
        for (i64 a3 = a2; a3 <= r2 / 6; a3++) {
            i64 r3 = r2 - a3, x3 = x2 ^ a3;
            for (i64 a4 = a3; a4 <= r3 / 5; a4++) {
                i64 r4 = r3 - a4, x4 = x3 ^ a4;
                for (i64 a5 = a4; a5 <= r4 / 4; a5++) {
                    i64 r5 = r4 - a5, x5 = x4 ^ a5;
                    for (i64 a6 = a5; a6 <= r5 / 3; a6++) {
                        i64 r6 = r5 - a6, x6 = x5 ^ a6;
                        for (i64 a7 = a6; a7 <= r6 / 2; a7++) {
                            i64 a8 = r6 - a7;
                            acc += x6 ^ a7 ^ a8;
                        }
                    }
                }
            }
        }
    }
    return acc;
}

static void calc_n(i64 n) {
    auto t1 = std::chrono::steady_clock::now();
    i64 max_a1 = n / 8;
    std::atomic<i64> next_a1{1}, total{0};
    unsigned nt = std::thread::hardware_concurrency();
    if (nt == 0) nt = 1;
    std::vector<std::thread> pool;
    for (unsigned i = 0; i < nt; i++) {
        pool.emplace_back([&] {
            i64 sum = 0;
            for (;;) {
                i64 a1 = next_a1.fetch_add(1);
                if (a1 > max_a1) break;
                sum += partial(n, a1);
            }
            total += sum;
        });
    }
    for (auto &t : pool) t.join();
    std::printf("n = %lld, ans = %lld\n", (long long)n, (long long)total.load());
    std::fflush(stdout);
    std::chrono::duration<double> d = std::chrono::steady_clock::now() - t1;
    std::fprintf(stderr, "n = %lld, cost = %.6fs\n", (long long)n, d.count());
}

int main() {
    for (i64 n : {100, 160, 300, 400, 500, 600}) calc_n(n);
    return 0;
}
