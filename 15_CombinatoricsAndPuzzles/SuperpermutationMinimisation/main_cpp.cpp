// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_py.py (the Rosetta Code C++ solution implements a different algorithm). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <functional>
#include <numeric>
#include <set>
#include <string>
#include <vector>

constexpr int MAXN = 7;

// All arrangements of the characters of s by position, in lexicographic index order (like itertools.permutations).
static void permute(const std::string &s, std::vector<bool> &used, std::string &cur, std::vector<std::string> &out)
{
    if (cur.size() == s.size()) {
        out.push_back(cur);
        return;
    }
    for (size_t i = 0; i < s.size(); i++) {
        if (used[i]) continue;
        used[i] = true;
        cur.push_back(s[i]);
        permute(s, used, cur, out);
        cur.pop_back();
        used[i] = false;
    }
}

static std::vector<std::string> permutations(const std::string &s)
{
    std::vector<std::string> out;
    std::vector<bool> used(s.size(), false);
    std::string cur;
    permute(s, used, cur, out);
    return out;
}

static std::string all_chars(int n) { return std::string("ABCDEFGHIJKLMNOPQRSTUVWXYZ").substr(0, n); }

static void check(const std::string &sp, const std::vector<std::string> &allperms)
{
    for (const auto &p : allperms)
        if (sp.find(p) == std::string::npos) {
            std::fprintf(stderr, "Not every permutation is in the superpermutation\n");
            std::exit(1);
        }
}

// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
static std::string s_perm0(int n)
{
    auto allperms = permutations(all_chars(n));
    std::string sp = allperms[0];
    std::set<std::string> tofind(allperms.begin() + 1, allperms.end());
    while (!tofind.empty()) {
        bool done = false;
        for (int skip = 1; skip < n && !done; skip++) {
            std::string tail = sp.substr(sp.size() - n).substr(0, skip);
            for (const auto &trial_add : permutations(tail)) {
                std::string trial_perm = (sp + trial_add).substr(sp.size() + trial_add.size() - n);
                if (tofind.count(trial_perm)) {
                    sp += trial_add;
                    tofind.erase(trial_perm);
                    done = true;
                    break;
                }
            }
        }
        if (!done) { std::fprintf(stderr, "no progress\n"); std::exit(1); }
    }
    check(sp, allperms);
    return sp;
}

// Concatenate all perms, last to first, if not already part of the concatenation.
static std::string s_perm1(int n)
{
    auto allperms = permutations(all_chars(n));
    std::sort(allperms.begin(), allperms.end());
    std::string sp;
    for (size_t i = allperms.size(); i-- > 0;)
        if (sp.find(allperms[i]) == std::string::npos) sp += allperms[i];
    check(sp, allperms);
    return sp;
}

// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
static std::string s_perm2(int n)
{
    auto allperms = permutations(all_chars(n));
    std::sort(allperms.begin(), allperms.end());
    std::string sp;
    size_t lo = 0, hi = allperms.size();  // perms[lo, hi) remain
    while (lo < hi) {
        const std::string &a = allperms[lo++];
        if (sp.find(a) == std::string::npos) sp += a;
        if (lo < hi) {
            const std::string &b = allperms[--hi];
            if (sp.find(b) == std::string::npos) sp += b;
        }
    }
    check(sp, allperms);
    return sp;
}

// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
static std::string s_perm3(int n, int sign)
{
    auto allperms = permutations(all_chars(n));
    std::sort(allperms.begin(), allperms.end());
    std::vector<std::string> perms = allperms;
    std::string sp;
    while (!perms.empty()) {
        std::string lastn = sp.size() < (size_t)n ? sp : sp.substr(sp.size() - n);
        size_t best = 0;
        int best_val = -1000000;
        for (size_t i = 0; i < perms.size(); i++) {
            int score = 0;
            for (size_t j = 0; j < perms[i].size() && j < lastn.size(); j++) score += perms[i][j] == lastn[j];
            if (sign * score > best_val) { best_val = sign * score; best = i; }
        }
        std::string nxt = perms[best];
        perms.erase(perms.begin() + best);
        if (sp.find(nxt) == std::string::npos) sp += nxt;
    }
    check(sp, allperms);
    return sp;
}

static std::string s_perm3_max(int n) { return s_perm3(n, 1); }
static std::string s_perm3_min(int n) { return s_perm3(n, -1); }

struct Algo {
    const char *name;
    const char *doc;
    std::string (*func)(int);
};

int main()
{
    const Algo algos[] = {
        {"s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", s_perm0},
        {"s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", s_perm1},
        {"s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", s_perm2},
        {"s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", s_perm3_max},
        {"s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", s_perm3_min},
    };
    std::vector<long> longest(MAXN + 1);
    long f = 1;
    for (int n = 0; n <= MAXN; n++) {
        if (n > 0) f *= n;
        longest[n] = f * n;
    }

    std::printf("Generate a short Superpermutation of n characters A... as a string using various algorithms.\n");
    std::vector<std::pair<std::string, double>> weights, runtimes;
    for (const auto &algo : algos) {
        std::printf("\n###\n### %s\n###\n", algo.name);
        std::printf("\n%s\n\n", algo.doc);
        double weight = 1.0, runtime = 0.0;
        for (int n = 1; n <= MAXN; n++) {
            const auto start = std::chrono::steady_clock::now();
            const std::string sp = algo.func(n);
            runtime += std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count();
            long len = (long)sp.size();
            double r = (double)len / (double)longest[n];
            double wt = r * r;
            std::printf("  For N=%d: SP length %5ld Max: %5ld Weight: %5.2f\n", n, len, longest[n], wt);
            weight *= wt;
        }
        weight = 1.0 / std::pow(weight, 1.0 / MAXN);
        std::printf("%*s Overall Weight: %5.2f\n", 29, "", weight);
        weights.emplace_back(algo.name, weight);
        std::fflush(stdout);
        std::fprintf(stderr, "  %s: %.1f seconds\n", algo.name, runtime);
        runtimes.emplace_back(algo.name, runtime);
    }

    std::printf("\n###\n### Algorithms ordered by shortest superpermutations first\n###\n");
    std::stable_sort(weights.begin(), weights.end(), [](const auto &a, const auto &b) { return a.second > b.second; });
    for (const auto &[name, w] : weights) std::printf("%12s (%.3f)\n", name.c_str(), w);
    std::fflush(stdout);

    std::fprintf(stderr, "\n###\n### Algorithms ordered by shortest runtime first\n###\n");
    std::stable_sort(runtimes.begin(), runtimes.end(), [](const auto &a, const auto &b) { return a.second < b.second; });
    for (const auto &[name, t] : runtimes) std::fprintf(stderr, "%12s (%.3f)\n", name.c_str(), t);
    return 0;
}
