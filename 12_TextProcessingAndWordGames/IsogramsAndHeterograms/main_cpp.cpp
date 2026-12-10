// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Transliterated from main_py.py (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <algorithm>
#include <cctype>
#include <fstream>
#include <iostream>
#include <map>
#include <string>
#include <vector>

// Returns n when every character of the word is used exactly n times, else 0
int isogramLevel(const std::string& word) {
    std::map<char, int> counts;
    for (char c : word) counts[std::tolower((unsigned char)c)]++;
    if (counts.empty()) return 0;
    int n = counts.begin()->second;
    for (const auto& kv : counts)
        if (kv.second != n) return 0;
    return n;
}

std::string pyList(const std::vector<std::string>& v) {
    std::string s = "[";
    for (size_t i = 0; i < v.size(); i++) s += (i ? ", '" : "'") + v[i] + "'";
    return s + "]";
}

int main() {
    std::ifstream in("rsc/unixdict.txt");
    std::vector<std::string> words;
    std::string line;
    while (std::getline(in, line)) {
        while (!line.empty() && std::isspace((unsigned char)line.back())) line.pop_back();
        words.push_back(line);
    }

    // Group words by n
    std::map<int, std::vector<std::string>> isograms;
    for (const auto& w : words) {
        int n = isogramLevel(w);
        if (n > 0) isograms[n].push_back(w);
    }
    // Longest first, then alphabetical
    for (auto& kv : isograms)
        std::sort(kv.second.begin(), kv.second.end(), [](const std::string& a, const std::string& b) {
            return a.size() != b.size() ? a.size() > b.size() : a < b;
        });

    // Largest n first
    for (auto it = isograms.rbegin(); it != isograms.rend(); ++it)
        if (it->first > 1)
            std::cout << "(" << it->second.size() << ") " << it->first << "-isograms: " << pyList(it->second) << "\n";

    const size_t minChars = 10;
    std::vector<std::string> large;
    for (const auto& w : isograms[1])
        if (w.size() > minChars) large.push_back(w);
    std::cout << "\n(" << large.size() << ") heterograms with more than " << minChars << " chars:\n";
    std::cout << pyList(large) << "\n";
}
