// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>

using Rec = std::pair<std::string, std::string>;

static void show(const std::string& title, const std::vector<Rec>& v) {
    std::cout << title << "\n";
    for (const auto& r : v) std::cout << r.first << " " << r.second << "\n";
}

int main() {
    std::vector<Rec> country_city = {
        {"UK", "London"}, {"US", "New York"}, {"US", "Birmingham"}, {"UK", "Birmingham"},
    };
    // std::stable_sort guarantees stability (std::sort does not)
    auto city_sorted = country_city;
    std::stable_sort(city_sorted.begin(), city_sorted.end(),
                     [](const Rec& a, const Rec& b) { return a.second < b.second; });
    auto country_sorted = country_city;
    std::stable_sort(country_sorted.begin(), country_sorted.end(),
                     [](const Rec& a, const Rec& b) { return a.first < b.first; });

    show("Original:", country_city);
    std::cout << "\n";
    show("When sorted by city:", city_sorted);
    std::cout << "\n";
    show("When sorted by country:", country_sorted);
    return 0;
}
