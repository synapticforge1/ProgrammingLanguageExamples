// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
#include <cstdio>
#include <vector>

// ---- the library ----
std::vector<long long> hailstone(long long n) {
    std::vector<long long> seq{n};
    while (n > 1) {
        n = (n & 1) ? 3 * n + 1 : n / 2;
        seq.push_back(n);
    }
    return seq;
}

// The library's own demo.
void hailMain() {
    auto h = hailstone(27);
    size_t len = h.size();
    std::printf("hailstone(27) has %zu elements, starts with [%lld, %lld, %lld, %lld] and ends with [%lld, %lld, %lld, %lld].\n",
                len, h[0], h[1], h[2], h[3], h[len - 4], h[len - 3], h[len - 2], h[len - 1]);
    size_t longest = 0;
    long longestN = 0;
    for (long i = 1; i < 100000; i++) {
        size_t l = hailstone(i).size();
        if (l > longest) { longest = l; longestN = i; }
    }
    std::printf("Maximum length %zu was found for hailstone(%ld) for numbers <100,000\n", longest, longestN);
}

// ---- the client ----
int main() {
    hailMain();

    const long upto = 100000;
    std::vector<long> freq(1000, 0);
    for (long i = 1; i < upto; i++) freq[hailstone(i).size()]++;
    size_t bestLen = 0;
    long best = 0;
    for (size_t k = 0; k < freq.size(); k++)
        if (freq[k] > best) { best = freq[k]; bestLen = k; }
    std::printf("The length of hailstone sequence that is most common for\n"
                "hailstone(n) where 1<=n<%ld, is %zu. It occurs %ld times.\n", upto, bestLen, best);
    return 0;
}
