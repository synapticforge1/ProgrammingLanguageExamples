// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
#include <cstdlib>
#include <print>
#include <vector>

static void nsieve(int n) {
    int count = 0;
    std::vector<unsigned char> flags(n, 0);
    for (int i = 2; i < n; i++) {
        if (!flags[i]) {
            count++;
            for (int j = i << 1; j < n; j += i) flags[j] = 1;
        }
    }
    std::println("Primes up to {:8} {:8}", n, count);
}

int main(int argc, char **argv) {
    int n = argc > 1 ? std::atoi(argv[1]) : 4;
    for (int i = 0; i < 3; i++) nsieve(10000 << (n - i));
}
