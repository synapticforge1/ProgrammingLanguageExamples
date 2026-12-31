// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py (the Rosetta Code C++ solution scans every number and prints one list, not the per-length lines of the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <string>
#include <vector>

struct Narcissistics {
    int max_len;
    uint64_t power[10] = {};
    std::vector<uint64_t> dsum;
    int count[10] = {};
    int len = 0;
    std::vector<uint64_t> results;

    explicit Narcissistics(int m) : max_len(m), dsum(m + 1, 0) {}

    void check_perm() {
        int out[10] = {};
        std::string s = std::to_string(dsum[0]);
        for (char d : s) {
            int c = d - '0';
            out[c] += 1;
            if (out[c] > count[c]) return;
        }
        if ((int)s.size() == len) results.push_back(dsum[0]);
    }

    void narc2(int pos, int d) {
        if (pos == 0) {
            check_perm();
            return;
        }
        while (true) {
            dsum[pos - 1] = dsum[pos] + power[d];
            count[d] += 1;
            narc2(pos - 1, d);
            count[d] -= 1;
            if (d == 0) break;
            d -= 1;
        }
    }

    void show(int n) {
        len = n;
        results.clear();
        for (int i = 0; i < 10; i++) {
            power[i] = 1;
            for (int j = 0; j < n; j++) power[i] *= i;
        }
        dsum[n] = 0;
        narc2(n, 9);
        std::sort(results.begin(), results.end());
        std::string output = "length " + std::to_string(n) + ": ";
        for (uint64_t r : results) output += std::to_string(r) + " ";
        std::cout << output << "\n";
    }
};

int main() {
    Narcissistics narc(8);
    for (int i = 1; i <= narc.max_len; i++) narc.show(i);
}
